#!/usr/bin/env python3
"""Draait de Lua-tests van Logistiek. Gebruik: python3 tests/logistiek/draai.py (vanuit de hoofdmap)."""
import glob, sys
from lupa import lua52
mislukt = 0
for pad in sorted(glob.glob("tests/logistiek/*_test.lua")):
    try:
        lua52.LuaRuntime().execute("dofile(...)", pad)
    except Exception as fout:
        mislukt += 1
        print(f"{pad}: {fout}")
sys.exit(1 if mislukt else 0)
