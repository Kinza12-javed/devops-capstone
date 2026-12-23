# Mistakes I made on Day 1

1. Used `chmod =x` instead of `+x`. It removed read and write too. Fix: chmod 755.
2. Tried `cd` into a folder with permission 600. No `x` means no entry. Fix: chmod 755.
3. Typed `password` instead of `passwd`. Fix: use the right command.
