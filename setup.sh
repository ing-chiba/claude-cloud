#!/bin/bash
cd "$(dirname "$0")"
mkdir -p ~/.claude && cp -R home/. ~/.claude/
install -m 755 runc /usr/local/bin/runc
