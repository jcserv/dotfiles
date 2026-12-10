#!/bin/bash
cat | "$HOME/.bun/bin/ccusage" statusline 2>/dev/null || echo "ccusage unavailable"
