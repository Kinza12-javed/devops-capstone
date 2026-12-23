#!/bin/bash
# Prints a quick server health report
echo "=== Health report: $(date) ==="
echo "--- Uptime ---"
uptime
echo "--- Disk ---"
df -h /
echo "--- Memory ---"
free -h
echo "--- Nginx ---"
if curl -s -o /dev/null http://localhost; then
  echo "nginx OK"
else
  echo "nginx DOWN"
fi
