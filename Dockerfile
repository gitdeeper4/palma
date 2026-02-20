# PALMA Dockerfile
# Multi-stage build for optimized container

# ------------------------------
# Stage 1: Builder
# ------------------------------
FROM python:3.11-slim as builder

WORKDIR /build

# Install system build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    gdal-bin \
    libgdal-dev \
    libgeos-dev \
    libproj-dev \
    libnetcdf-dev \
    libhdf5-dev \
    && rm -rf /var/lib/apt/lists/*

# Set GDAL environment
ENV GDAL_VERSION=$(gdal-config --version) \
    CPLUS_INCLUDE_PATH=/usr/include/gdal \
    C_INCLUDE_PATH=/usr/include/gdal

# Copy requirements
COPY requirements.txt .
COPY pyproject.toml .
COPY setup.cfg .

# Create wheel files
RUN pip wheel --no-cache-dir --wheel-dir /build/wheels -r requirements.txt

# ------------------------------
# Stage 2: Runtime
# ------------------------------
FROM python:3.11-slim

# Set environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    DEBIAN_FRONTEND=noninteractive \
    TZ=UTC \
    PALMA_HOME=/opt/palma \
    PALMA_CONFIG=/etc/palma/config.yaml \
    PALMA_DATA=/var/lib/palma/data \
    PALMA_LOGS=/var/log/palma

# Create palma user
RUN groupadd -r palma && useradd -r -g palma -m -d /opt/palma palma

# Install runtime dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    gdal-bin \
    libgdal30 \
    libgeos-c1v5 \
    libproj25 \
    libnetcdf19 \
    libhdf5-103-1 \
    curl \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

# Copy wheels from builder
COPY --from=builder /build/wheels /wheels

# Install PALMA and dependencies
RUN pip install --no-cache-dir --no-index --find-links=/wheels -r /wheels/requirements.txt \
    && rm -rf /wheels

# Copy application code
COPY . /opt/palma/src
WORKDIR /opt/palma/src

# Install PALMA package
RUN pip install -e . \
    && pip install ".[dashboard]" ".[pipeline]"

# Create necessary directories
RUN mkdir -p $PALMA_DATA $PALMA_LOGS /etc/palma /opt/palma/config/sites \
    && chown -R palma:palma /opt/palma /var/lib/palma /var/log/palma /etc/palma

# Copy default configuration
COPY config/palma.default.yaml /etc/palma/config.default.yaml
COPY config/sites/*.yaml /opt/palma/config/sites/

# Create entrypoint script
RUN echo '#!/bin/bash\n\
set -e\n\
\n\
# Copy default config if not exists\n\
if [ ! -f "$PALMA_CONFIG" ]; then\n\
    cp /etc/palma/config.default.yaml "$PALMA_CONFIG"\n\
fi\n\
\n\
# Set up database if needed\n\
if [ "$PALMA_SETUP_DB" = "true" ]; then\n\
    echo "Setting up database..."\n\
    alembic upgrade head\n\
fi\n\
\n\
# Execute command\n\
exec "$@"\n\
' > /entrypoint.sh && chmod +x /entrypoint.sh

# Expose ports
EXPOSE 8000 8501 5555

# Set user
USER palma

# Set entrypoint
ENTRYPOINT ["/entrypoint.sh"]

# Default command
CMD ["python", "-m", "palma", "--help"]

# ------------------------------
# Labels
# ------------------------------
LABEL org.opencontainers.image.title="PALMA Oasis Monitoring"
LABEL org.opencontainers.image.description="Phyto-Aquifer Long-Wave Microclimate Analysis Framework"
LABEL org.opencontainers.image.version="1.2.0"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.url="https://palma-oasis.netlify.app"
LABEL org.opencontainers.image.source="https://gitlab.com/gitdeeper4/palma"
LABEL org.opencontainers.image.documentation="https://palma-oasis.readthedocs.io"
LABEL org.opencontainers.image.authors="Samir Baladi <gitdeeper@gmail.com>"
LABEL org.opencontainers.image.created="2026-02-19"
