#!/bin/bash
# Usage: ./log-analyzer.sh sample.log
FILE=$1
if [ -z "$FILE" ]; then
  echo "Usage: ./log-analyzer.sh <logfile>"
  exit 1
fi
echo "Total lines: $(wc -l < $FILE)"
echo "ERROR count: $(grep -c ERROR $FILE)"
echo "WARN count: $(grep -c WARN $FILE)"
echo "--- Most common errors ---"
grep ERROR $FILE | cut -d' ' -f4- | sort | uniq -c | sort -rn
