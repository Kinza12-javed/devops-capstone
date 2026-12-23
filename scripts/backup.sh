#!/bin/bash
# Backs up ~/lab into a dated tar.gz file
DEST=~/backups
mkdir -p $DEST
NAME="backup-$(date +%Y-%m-%d_%H-%M).tar.gz"
tar -czf "$DEST/$NAME" -C ~ lab
echo "Backup created: $DEST/$NAME"
ls -lh $DEST
