#!/usr/bin/env python3
# Quick fix for CMBF parameter
import fileinput
import re

with fileinput.FileInput('palma/parameters/cmbf.py', inplace=True) as file:
    for line in file:
        if 'delta_ws = desert' in line:
            print(line.replace('delta_ws = desert', 'delta_ws = desert.get'))
        else:
            print(line, end='')
