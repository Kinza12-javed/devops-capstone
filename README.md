# DevOps Capstone: Day 1

Day 1 of my 10-day hands-on DevOps challenge. Topics: Linux, shell scripting and Git.
This file explains everything I practiced, in simple words. You do not need any experience to follow it. Every part has the idea, the commands, and the reason why.

---

## Words you will see (read this first)
- **Terminal**: the window where I type commands. I used Ubuntu inside Windows (WSL), which gives a real Linux terminal on a Windows laptop.
- **Shell (bash)**: the program that reads my commands. Think of it as a waiter: I say what I want, it tells the computer.
- **`sudo`**: "run this as the administrator". It asks for my Ubuntu password.
- **`apt install`**: Ubuntu's app store for the terminal. `sudo apt install -y nginx` downloads and installs nginx.
- **`~/lab`**: a practice folder in my home folder where I tried commands safely.
- **Script**: a text file that contains a list of commands.
- **Log**: a diary that a program writes by itself (what happened and when).
- **`HEAD`** (Git): "the commit I am standing on right now". `HEAD~1` means one commit before it.
- **`origin`** (Git): the nickname Git gives to the GitHub copy of my repo.
- **Commit code** (like `d952062`): a short ID Git gives every commit.

---

## Part 1: Moving around in Linux

**Reading the prompt.** In `jawed@laptop:~/lab$`, `jawed` is the user, `laptop` is the computer, `~/lab` is the folder I am in, and `~` means my home folder (`/home/jawed`).

**Paths.** A path is the address of a file or folder. An absolute path starts from the top (`/home/jawed/lab`). A relative path starts from where I am now (`lab/a`).

| Command | What it does |
|---|---|
| `pwd` | Shows which folder I am in |
| `ls` | Lists files and folders |
| `ls -la` | Long list, including hidden files |
| `cd folder` | Goes into a folder |
| `cd ..` | Goes one folder up |
| `cd ~` | Goes to my home folder |
| `mkdir -p a/b/c` | Creates folders, even nested ones (`-p`: no error if it already exists) |
| `touch file.txt` | Creates an empty file |
| `echo "hello" > file.txt` | Writes text into a file (replaces the old text) |
| `echo "more" >> file.txt` | Adds a line at the end of a file |
| `cat file.txt` | Shows what is inside a file |
| `cp a.txt b.txt` | Copies a file |
| `mv a.txt folder/` | Moves or renames a file |
| `rm file.txt` | Deletes a file (there is no recycle bin) |
| `tree` | Shows folders and files as a tree (install with `sudo apt install -y tree`) |

**Dots, explained**
- A lone `.` means "this folder". A lone `..` means "the folder above". They exist in every folder and are shortcuts, not real files. Example: if I am in `/home/jawed/devops-capstone`, then `.` is that folder and `..` is `/home/jawed`.
- To see the real name of `..`, run `realpath ..`, or run `cd ..` and then `pwd`.
- A name that starts with a dot (like `.git`, `.bashrc`, `.gitconfig`) is a real hidden file or folder. `ls` hides it, `ls -a` shows it.
- In `ls -l`, the first letter of each line is the type: `d` is a folder, `-` is a normal file.

**Where are my Linux files in Windows?** Open `\\wsl.localhost\Ubuntu\home\jawed` in Windows Explorer, or run `explorer.exe .` inside Ubuntu.

**`>` and `>>`.** `>` replaces what is in the file. `>>` adds to the end. The file is created if it does not exist.

---

## Part 2: File permissions

**Why this part matters.** Linux is a system with many users, and every file says **who may do what** with it. On a server this protects secrets (like SSH keys) and stops mistakes. It is also the reason a script gives "Permission denied" the first time, which every DevOps beginner meets.

### Overview: all commands and ideas of this part

| Command or idea | What it does |
|---|---|
| `ls -l` | Shows the permissions of each file |
| `r`, `w`, `x` | Read (4), write (2), execute (1) |
| `chmod +x file` | Adds the "run" permission and keeps everything else |
| `chmod 755 file` | Sets the permissions with numbers |
| `chmod 400 key.pem` | Makes a file readable only by me |
| `./script.sh` | Runs a script in the current folder |
| `cat script.sh` | Shows the text inside a script (does not run it) |
| `mkdir`, `chmod 000/600/755 folder` | Folder permissions: why `cd` can be denied |

### 2.1 Reading `ls -l`
```
# Long list: the first 10 characters are the permissions
ls -l run.sh
```
Example output:
```
-rwxr-xr-x 1 jawed jawed 31 Dec 22 10:15 run.sh
```
Take the first 10 characters, `-rwxr-xr-x`, and split them:

| Characters | Meaning |
|---|---|
| 1st: `-` | Type: `-` is a file, `d` is a folder |
| 2nd to 4th: `rwx` | What the **owner** can do |
| 5th to 7th: `r-x` | What the **group** can do |
| 8th to 10th: `r-x` | What **everyone else** (others) can do |

A dash means "not allowed". So the owner can read, write and run; the group and others can read and run but not change.

### 2.2 The three permissions and their numbers
| Letter | Meaning | Number |
|---|---|---|
| `r` | read (open and look) | 4 |
| `w` | write (change) | 2 |
| `x` | execute (run a file, or enter a folder) | 1 |

For each person I **add** the numbers that are allowed, then write three digits: owner, group, others.
- `rwx` = 4 + 2 + 1 = **7**
- `r-x` = 4 + 1 = **5**
- `r--` = **4**

So `rwxr-xr-x` is **755**, and `-rwxr-xr--` would be 754.

The numbers I use most:

| Number | Shape | Used for |
|---|---|---|
| 755 | `rwxr-xr-x` (owner everything, others read and run) | scripts and folders |
| 644 | `rw-r--r--` (owner read and write, others read only) | normal files |
| 600 | `rw-------` (only the owner) | private files |
| 400 | `r--------` (only the owner can read) | SSH key files |

### 2.3 `chmod +x`: making a script runnable
I made a tiny script `run.sh` that only prints a sentence:
```
# run.sh prints one sentence
echo "Script chal gaye"
```
A new file (made with `nano`, `touch` or `echo >`) always starts as **644**, which is `rw-r--r--`. That means **nobody** has the `x` (execute) permission. So when I tried to run it:
```
./run.sh
```
```
bash: ./run.sh: Permission denied
```
Linux refused because the file is not allowed to run. Reading the text and running the file are different things.

**The fix is `chmod +x`.** `+x` means "add the x permission". Here is the permission box before and after:

```
                 owner   group   others
BEFORE  (644)    r  w  -   r  -  -   r  -  -     -rw-r--r--
                          chmod +x run.sh
AFTER   (755)    r  w  x   r  -  x   r  -  x     -rwxr-xr-x
```
Or as a table:

| | owner | group | others |
|---|---|---|---|
| read `r` | yes | yes | yes |
| write `w` | yes | no | no |
| execute `x`, **before** | no | no | no |
| execute `x`, **after** `+x` | **yes** | **yes** | **yes** |

What happened:
- `+x` put an `x` in all three places: owner, group and others. Now everyone can run it.
- It **did not touch** `r` and `w`. They stay exactly as they were. That is what "add" means, and it is why `+x` is the safe command to use.
- The result `rwxr-xr-x` is the same as the number **755**. So `chmod +x run.sh` and `chmod 755 run.sh` give the same result for a normal new file.
- If I want to add run permission **only for me**, I write `chmod u+x run.sh` (`u` = user, the owner).

```
chmod +x run.sh
ls -l run.sh
./run.sh
```
```
-rwxr-xr-x 1 jawed jawed 31 Dec 22 10:15 run.sh
Script chal gaye
```

**Why a script needs `r` and `x` both:** `x` lets Linux start it, and `r` lets bash read the commands inside. A script with `x` but without `r` still fails.

**`cat` vs `./`:**
- `cat run.sh` shows the text inside (needs `r`). Output: `echo "Script chal gaye"`.
- `./run.sh` runs it (needs `r` and `x`). Output: `Script chal gaye`.

They show different things: the commands inside, or the result of running them. The `./` means "the file in this folder", because Linux does not look in the current folder by default.

### 2.4 Folder permissions: why `cd` said "Permission denied"
Folders use the same letters `r`, `w`, `x`, but they mean something different:

| Letter | On a file | On a folder |
|---|---|---|
| `r` | open and read it | see the **names** inside (`ls`) |
| `w` | change it | create and delete things inside |
| `x` | run it | **go inside** it (`cd`) |

I tested this on a folder called `kinza`:
```
mkdir kinza
chmod 000 kinza     # nobody may do anything
cd kinza
```
```
bash: cd: kinza: Permission denied
```
Then I tried `600` (`rw-`, which has **no** `x`). It gave the same error, because without `x` nobody can enter. Then I fixed it:
```
chmod 755 kinza
cd kinza
```
Now it worked, because `755` has `x` for everyone.

| Number I set on the folder | Has `x`? | Result of `cd kinza` |
|---|---|---|
| `000` | no | Permission denied |
| `600` | no | Permission denied |
| `755` | yes | Works |

The lesson: for a **file**, `x` means "may run". For a **folder**, `x` means "may enter". A normal folder is 755.

### 2.5 SSH keys use `chmod 400`
When I connect to a server (from Day 2 on), I log in with a **key file** (for example `mykey.pem`). SSH refuses a key that other users could read, because anyone could then steal it. So:
```
# Only I can read it, nobody can change or run it
chmod 400 mykey.pem
```
A key is not a script, so it never gets `+x`. The **private** key stays on my laptop only. The server keeps the matching public key. I never put a `.pem` file in Git (my `.gitignore` blocks it).

### 2.6 What I learned in this part
- `r`, `w`, `x` are three separate permissions: 4, 2, 1.
- A new file is 644 and cannot run. `chmod +x` adds the run permission for owner, group and others, and keeps everything else.
- A script needs `r` **and** `x`. A folder needs `x` so I can `cd` into it.
- Keys are `chmod 400` and never go to GitHub.

---

## Part 3: Searching and pipes

**Why this part matters.** On a server there are thousands of files and long log files. I cannot read them by eye. I need tools that **find** a file, **search** inside files, and **count or sort** lines. The idea that ties them together is the **pipe**: the output of one small tool becomes the input of the next.

### Overview: all commands of this part

| Command | What it does |
|---|---|
| `grep word file` | Shows the lines that contain `word` |
| `grep -i word file` | Same, ignoring capital or small letters |
| `grep -v word file` | Shows the lines that do **not** contain `word` |
| `grep -c word file` | Only counts the matching lines |
| `grep -n word file` | Shows line numbers |
| `grep -r word folder` | Searches inside every file of a folder |
| `find folder -name "*.sh"` | Finds files by **name** |
| `find folder -type d` / `-type f` | Finds only folders / only files |
| `sort file` | Puts the lines in order |
| `uniq -c` | Counts repeated lines next to each other |
| `wc -l file` | Counts lines |
| `cmd1 \| cmd2` | Pipe: sends the output of `cmd1` into `cmd2` |

The examples below use a small practice file `fruits.txt`:
```
apple
banana
apple
mango
apple
banana
```

### 3.1 `grep`: search **inside** files
```
# Shows only the lines that contain "apple"
grep apple fruits.txt
```
```
apple
apple
apple
```
The options change what I get:
- `grep -c apple fruits.txt` prints `3` (only the count).
- `grep -n apple fruits.txt` prints `1:apple`, `3:apple`, `5:apple` (line number, then the line).
- `grep -v apple fruits.txt` prints `banana`, `mango`, `banana` (everything **except** apple).
- `grep -i APPLE fruits.txt` still finds `apple` (ignores letter case).

### 3.2 `grep -r`: search a whole folder
```
# Looks inside every file under ~/lab for the word "echo"
grep -r "echo" ~/lab
```
Output (I got this line):
```
/home/jawed/lab/run.sh:echo "Script chal gaye"
```
The format is `file name:the line`. This tells me **which file** has the word and **what the line says**. On a server this is how I find which config file holds a setting I forgot.

### 3.3 `find`: search by **file name**
`grep` looks at text **inside** files. `find` looks at the **names** of files and folders.
```
# Finds every file in ~/lab whose name ends with .sh
find ~/lab -name "*.sh"
```
```
/home/jawed/lab/run.sh
/home/jawed/lab/hello.sh
```
- `~/lab` is **where** to look. `find` also searches all subfolders.
- `-name "*.sh"` is **what** to look for. The `*` means "anything", so `*.sh` is "any name ending in `.sh`". The quotes stop the shell from changing the `*` before `find` sees it.
- `-type d` finds folders only, `-type f` finds files only. I can combine them: `find ~/lab -type f -name "*.txt"`.

Remember it like this: **`grep` = words inside files, `find` = names of files.**

### 3.4 `sort`, `uniq -c`, `wc -l`
- `sort fruits.txt` puts the lines in alphabetical order: `apple apple apple banana banana mango`.
- `uniq -c` counts how many times a line repeats, **but only when the same lines are next to each other**. On the unsorted file it counts each line as `1`, which is useless. So I always `sort` first.
- `wc -l` counts lines. `wc -l fruits.txt` prints `6 fruits.txt`. With `wc -l < fruits.txt` it prints just `6`, without the file name (the `<` feeds the file in as input). This clean number is what my scripts use.

### 3.5 The pipe `|`: connecting tools
The pipe `|` takes the output of the command on its left and gives it to the command on its right.
```
# Counts how often each fruit appears, most common first
sort fruits.txt | uniq -c | sort -rn
```
```
      3 apple
      2 banana
      1 mango
```
Read it from left to right, one step at a time:
1. `sort fruits.txt` puts equal lines next to each other.
2. `uniq -c` counts each group: `3 apple`, `2 banana`, `1 mango`.
3. `sort -rn` sorts those counts. `-n` means sort **as numbers** (so 10 counts as bigger than 9, not smaller as it would in alphabetical order). `-r` means **reverse**, so the biggest number comes first.

This three-step pattern finds the most common item in any long file. In Part 5 I use exactly this to find the most common error in a log.

### 3.6 What I learned in this part
- `grep` searches inside files, `find` searches file names.
- `grep -r` searches a whole folder and shows `file:line`.
- Always `sort` before `uniq -c`.
- A pipe lets small tools work together like an assembly line.

---

## Part 4: Checking a server's health

**Why I practiced this on my laptop.** Ubuntu inside WSL is real Linux. Every command below works exactly the same on a real server (for example an AWS EC2 machine on Day 2). So I learned the commands here for free, and later I will only change the machine, not the commands.

A DevOps engineer's first job on a server is to answer four questions: Is it busy? Is the disk full? Is the memory full? Is the service running? These commands answer them.

| Command | Question it answers |
|---|---|
| `uptime` | How long has it run, and how busy is it? |
| `df -h` | How full is the disk? |
| `free -h` | How full is the memory? |
| `ps` / `ps aux` / `top` | Which programs are running? |
| `sudo ss -tulpn` | Which ports are open, and which program owns them? |
| `curl -I http://localhost` | Is the web server answering? |

### 4.1 uptime: is the machine busy?
```
# Shows how long the machine is running and the load average
uptime
```
Output I got: the three numbers at the end were `0.04, 0.03, 0.00`.

**Load average** = how busy the CPU was over the last **1, 5 and 15 minutes** (the three numbers, in that order). Think of a shop with one cashier: 0 means no customers, 1 means one customer being served, 3 means one being served and two waiting in the line. Compare the number with the CPU cores (`nproc` shows them). My values are near 0, so the machine was resting. If the 1-minute number is bigger than the 15-minute number, the machine is getting busier; if it is smaller, it is calming down. The 5-minute number is the middle step, which helps to see the direction.

### 4.2 df -h: is the disk full?
```
# Shows disk usage in readable sizes
df -h
```
Example output (my numbers were different, the shape is the same):
```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdc       1007G   12G  944G   2% /
```
- `-h` means **human-readable** (GB and MB instead of a huge count of blocks).
- Look at the line with `Mounted on /`. That is the main disk of my Ubuntu.
- `Use%` is the important column. Near 100% is dangerous, because programs cannot write any more and servers start failing.
- Note: my Windows C: drive is a different disk (it shows as `/mnt/c`). It was 99% full, which is a reminder to watch Use% on every disk.

### 4.3 free -h: is the memory full?
```
# Shows RAM and swap usage
free -h
```
Example shape:
```
               total   used   free  shared  buff/cache  available
Mem:           3.8Gi  400Mi  3.0Gi   2Mi       450Mi       3.2Gi
Swap:          1.0Gi     0B  1.0Gi
```
- `total` is all RAM, `used` is what programs use now.
- **`available`** is the number that matters: how much new programs can still use.
- **Swap** is emergency memory on the disk. It is slow, and it is used only when RAM is full. `Swap used = 0B` means the machine is healthy.

### 4.4 ps, ps aux, top: which programs are running?
```
ps
ps aux
top
```
- `ps` showed only **two** programs for me: `bash` (my terminal) and `ps` itself. That is correct, because plain `ps` shows only the programs started from **my own terminal**.
- `ps aux` shows **every program of every user** (the whole machine, including system programs and nginx). `a` = all users, `u` = show the owner, `x` = also programs without a terminal.
- `top` is a live screen that keeps refreshing. Press `q` to quit.

### 4.5 Ports: which door is open?
A **port** is a numbered door on a computer. Each service waits at its own door. Port **80** is a web server (http), **22** is SSH (remote login), **53** is DNS (name to address lookup), **323** is the time service (chrony).

```
# t = TCP, u = UDP, l = only listening, p = show program, n = show numbers
sudo ss -tulpn
```
Example shape of the output (shortened):
```
Netid State  Local Address:Port   Process
udp   UNCONN 127.0.0.53%lo:53     systemd-resolve
udp   UNCONN 127.0.0.1:323        chronyd
tcp   LISTEN 0.0.0.0:80           nginx
tcp   LISTEN [::]:80              nginx
```
- `LISTEN` means a program is waiting at that door.
- `127.0.0.x` means only this machine can reach that door. `0.0.0.0:80` means anyone can reach it.
- `0.0.0.0:80` is the **IPv4** line and `[::]:80` is the **IPv6** line. An **IP address** is a computer's address on a network, and IPv4 (like `172.18.204.165`) and IPv6 (like `2001:db8::1`) are two ways of writing it. nginx listens on both, so there are two lines.
- I used `sudo ss -tulpn | grep 80`. The `|` (pipe) sends the output to `grep`, which keeps only lines that contain `80`, so I saw only the web server lines. (`grep :80` is even more exact.)

### 4.6 nginx: a real service to monitor
My laptop is not a real server, so there was no real service to watch. **nginx** is a real web server used on real servers. I installed it to get a real program that I can start, stop and check, exactly like on a server.

```
sudo apt update            # refresh the list of available software (do it first)
sudo apt install -y nginx  # install nginx (-y answers "yes" automatically)
sudo service nginx start   # start it
sudo service nginx status  # check it
curl -I http://localhost   # ask it for a reply
```
- `apt update` only refreshes the list. `apt install` really installs. I run `install` once only.
- In `status`, **`active (running)`** means it works. Press `q` to leave that screen.
- `curl -I` fetches only the top lines of the reply. **`HTTP/1.1 200 OK`** means the web server answered. I never typed a port, because the default port for http is 80.
- `service` controls the program directly and needs **no port**. `curl` talks to the program **through port 80**, so it needs one. This is the difference between the two.

Now the opposite test:
```
sudo service nginx stop
curl -I http://localhost
```
The result was `Connection refused`. Nobody is waiting at port 80 any more, so the door is closed. This is how I know a service is down. I started it again with `sudo service nginx start`. My `health.sh` script (Part 5) does this exact check: if `curl` works it prints `nginx OK`, otherwise `nginx DOWN`.

### 4.7 What I learned in this part
- Four questions on every server: busy (`uptime`), disk (`df -h`), memory (`free -h`), service (`curl` and `ss`).
- Look at `Use%` on disk and `available` on memory, not at the biggest numbers.
- `Connection refused` means the program is not running at that port.
- The same commands will be used on AWS on Day 2.

---

## Part 5: Shell scripts and cron

**Why this part matters.** A DevOps engineer does not repeat the same commands by hand every day. They write the commands once in a **script**, and let the computer run it automatically on a schedule with **cron**. In this part I built three real scripts (a health report, a log analyzer and a backup) and made one of them run by itself.

### Overview: all commands and ideas of this part

| Command or idea | What it does |
|---|---|
| `nano file` | Opens a simple text editor in the terminal |
| `#!/bin/bash` | First line of a script: "run this with bash" |
| `chmod +x script.sh` | Gives the script permission to run |
| `./script.sh` | Runs the script |
| `NAME=value` and `$NAME` | A variable: store a value, use it later |
| `$(command)` | Runs a command and puts its result in place |
| `$1` | The first word typed after the script name |
| `if ... then ... else ... fi` | Makes a decision |
| `>>` | Adds output to the end of a file |
| `tar -czf` | Packs and compresses a folder into one file |
| `crontab -e` / `crontab -l` | Edits / shows my scheduled jobs |
| `* * * * *` | The five time fields of a cron job |

### 5.1 Four words: shell, bash, script, log
- **Shell**: the program that reads my commands and runs them. **bash** is the most common shell on Linux, and it is the one I use.
- **Script**: a text file that contains a list of commands. Instead of typing ten commands, I run one file.
- **Log**: a diary that a program writes by itself (what happened and when). Scripts and servers write logs, and I read them to find problems.
- **Comment**: a line that starts with `#`. It is a note for humans, and the computer ignores it. (The very first line `#!/bin/bash` is special: it tells Linux which program runs the file.)

### 5.2 Writing a script with `nano`
I write a script in the `nano` editor:
```
# Opens (or creates) the file in nano
nano health.sh
```
Then I type or paste the commands. The keys are shown at the bottom of the screen (`^` means Ctrl):
- `Ctrl+O`, then `Enter`: save.
- `Ctrl+X`: exit.
- `Ctrl+K`: cut a whole line. `Ctrl+W`: search.

To run it, the file needs the `x` permission (Part 2):
```
chmod +x health.sh
./health.sh
```
For a tiny file of one line I can use `echo "text" > file` (Part 1). For a script with many lines, `nano` is easier.

### 5.3 Script basics I used
- `NAME=value` stores a value in a **variable** (no spaces around `=`). `$NAME` uses it later.
- `$(command)` runs the command and puts its **result** in place. For example `$(date)` becomes the current date and time.
- `$1` is the first word typed after the script name. If I run `./log-analyzer.sh sample.log`, then `$1` is `sample.log`.
- `if ... then ... else ... fi` makes a decision. `fi` is `if` backwards and closes it.
- `>>` adds the output to the end of a file instead of printing it on the screen.

### 5.4 Script 1: `health.sh` (server health report)
**Purpose:** print the checks from Part 4 as one tidy report.
```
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
```
Line by line:
- `echo "=== Health report: $(date) ==="` prints a title with the current time.
- `uptime`, `df -h /`, `free -h` run the Part 4 commands. `df -h /` checks only the main disk.
- The `if` line asks `curl` to visit `http://localhost`. `-s` means silent and `-o /dev/null` throws the page away, because I only care **whether nginx answered**. If it answered, the command succeeded and the script prints `nginx OK`. If nginx is stopped, `curl` fails and it prints `nginx DOWN`.
- The script only **checks and reports**. It never starts or stops nginx.

Output (the shape; my numbers differ, and the last line was `nginx OK`):
```
=== Health report: Tue Dec 22 11:47:01 PKT 2026 ===
--- Uptime ---
 11:47:01 up 2:10, 1 user, load average: 0.04, 0.03, 0.00
--- Disk ---
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdc       1007G   12G  944G   2% /
--- Memory ---
               total   used   free  shared  buff/cache  available
Mem:           3.8Gi  400Mi  3.0Gi   2Mi       450Mi       3.2Gi
Swap:          1.0Gi     0B  1.0Gi
--- Nginx ---
nginx OK
```
If I stop nginx first (`sudo service nginx stop`), the last line changes to `nginx DOWN`.

### 5.5 Script 2: `log-analyzer.sh` (summary of a log file)
**Purpose:** read a log file and tell me how many errors there are and which one is the most common.

`sample.log` is a practice log I made (a real server log looks the same, only longer):
```
2026-12-22 10:01:05 INFO User login ok
2026-12-22 10:01:09 ERROR Database connection failed
2026-12-22 10:02:15 INFO Page opened
2026-12-22 10:03:40 ERROR Database connection failed
2026-12-22 10:04:10 WARN Disk almost full
2026-12-22 10:05:00 ERROR Timeout on payment
2026-12-22 10:06:30 INFO User logout
2026-12-22 10:07:12 ERROR Database connection failed
```
Each line is: date, time, level (`INFO` normal, `WARN` warning, `ERROR` problem), then the message.

The script:
```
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
```
Line by line:
- `FILE=$1` stores the file name I typed after the script name.
- `if [ -z "$FILE" ]` means "if I typed nothing". Then the script prints how to use it and stops (`exit 1`). So `./log-analyzer.sh` alone prints `Usage: ./log-analyzer.sh <logfile>`.
- `wc -l < $FILE` counts the lines. `grep -c ERROR $FILE` counts the lines that contain ERROR. `grep -c WARN` does the same for WARN.
- The last line is a pipe with five steps (Part 3):
  1. `grep ERROR $FILE` keeps only the ERROR lines.
  2. `cut -d' ' -f4-` cuts every line at the spaces (`-d' '`) and keeps field 4 to the end (`-f4-`). That removes the date, time and level, so only the message is left.
  3. `sort` puts equal messages together.
  4. `uniq -c` counts each message.
  5. `sort -rn` puts the biggest count first.

Output for `./log-analyzer.sh sample.log`:
```
Total lines: 8
ERROR count: 4
WARN count: 1
--- Most common errors ---
      3 Database connection failed
      1 Timeout on payment
```
In one glance I know the most common problem is the database connection.

### 5.6 Script 3: `backup.sh` (dated backup)
**Purpose:** pack my `~/lab` folder into one dated compressed file.
```
#!/bin/bash
# Backs up ~/lab into a dated tar.gz file
DEST=~/backups
mkdir -p $DEST
NAME="backup-$(date +%Y-%m-%d_%H-%M).tar.gz"
tar -czf "$DEST/$NAME" -C ~ lab
echo "Backup created: $DEST/$NAME"
ls -lh $DEST
```
Line by line:
- `DEST=~/backups` stores the folder where backups go, which is `/home/jawed/backups`. `mkdir -p $DEST` creates it if it does not exist (this is where the `backups` folder comes from).
- `NAME=...` builds a file name from the date and time, for example `backup-2026-12-23_01-05.tar.gz`. The date inside the name makes every backup unique.
- `tar -czf file -C ~ lab` creates the backup: `c` create, `z` compress, `f` the file name comes next. `-C ~ lab` means "first go to my home folder, then pack the folder `lab`". (`-zcf` is the same thing, the order of the letters does not matter.)
- `ls -lh $DEST` lists the backups with sizes.

Output (example):
```
Backup created: /home/jawed/backups/backup-2026-12-23_01-05.tar.gz
total 4.0K
-rw-r--r-- 1 jawed jawed 198 Dec 23 01:05 backup-2026-12-23_01-05.tar.gz
```
Things to remember about a backup:
- It is a **snapshot** of that moment. If I change a file in `lab` later, or add a new file, the old backup does **not** change. To capture the new state I run `./backup.sh` again.
- Every run makes a **new** file. If I run it twice in the same minute, the name is the same, so the second replaces the first.
- To check what is inside without opening it: `tar -tzf ~/backups/backup-....tar.gz`.
- To get the files back (into a test folder): `mkdir ~/restore-test` then `tar -xzf ~/backups/backup-....tar.gz -C ~/restore-test`. A backup you have never restored is not a proven backup.

### 5.7 cron: running a script by itself
**cron** is the clock of Linux. It reads a list of jobs (my **crontab**) and runs each job at its time, with nobody typing. On Ubuntu it starts by itself when Ubuntu starts. On a real server it runs all the time. On my laptop it runs only while Ubuntu is open.

```
# Opens my list of jobs in an editor (the first time it asks which editor: choose nano)
crontab -e
# Only shows my list, does not change it
crontab -l
```
The file that opens first has many lines starting with `#`. Those are only comments that explain the format. My job goes at the **bottom**.

A job line has **five time fields**, then the command:
```
# minute  hour  day-of-month  month  day-of-week   command
  *       *     *             *      *             command
```
A `*` means "every". So:
- `* * * * *` runs every minute.
- `0 2 * * *` runs every day at 2:00 AM (minute 0, hour 2).

My job:
```
* * * * * /home/jawed/devops-capstone/scripts/health.sh >> /home/jawed/health.log 2>&1
```
- It needs the **full path** of the script, because cron does not start in my folder.
- `>> /home/jawed/health.log` adds the script's output to the end of a log file, so each run adds a new report.
- `2>&1` also sends the **error** messages into the same file, so nothing is lost.

I used every minute first, **only to test**. After one or two minutes I looked at the result:
```
cat ~/health.log
```
It showed the health reports, one after another, each with its own time (for example `=== Health report: ... 11:47:01 ... ===`). That proved cron had run my script by itself, which is the log that the job writes.

Then I changed the job to run once a day, so the log does not fill up:
```
0 2 * * * /home/jawed/devops-capstone/scripts/health.sh >> /home/jawed/health.log 2>&1
```
`crontab -l` should now show this line with `0 2`, not `* * * * *`.

### 5.8 What I learned in this part
- A script is a file of commands. It needs `#!/bin/bash` on top and `chmod +x` to run.
- Variables, `$(...)`, `$1` and `if` are enough to build useful scripts.
- A backup is a snapshot. Every run is a new file.
- cron runs a script on a schedule. The five fields are minute, hour, day, month, weekday.
- Logs are how a job tells me what it did, even when I am not watching.

---

## Part 6: Git

Git is a time machine for files. It saves snapshots called commits, and everything stays on my own computer.

### The three places
1. **Working folder**: where I edit files.
2. **Staging**: `git add` puts chosen files in a box for the next snapshot.
3. **Repository**: `git commit -m "note"` seals the box and saves the snapshot in history.

**Why staging?** It lets me choose what goes into a commit. If `health.sh` is finished and `backup.sh` is half done, I can `git add health.sh` and commit only that. `git add .` means "everything".

**Commit saves only on my laptop.** Git keeps its history in a hidden `.git` folder inside the project (created by `git init`). My name and email are in `~/.gitconfig`. GitHub gets commits only when I `git push`.

**Flags.** `-m` is "message": the note that explains the commit (it is stored in history, not in any file). Without `-m`, Git opens an editor. `--oneline` prints each commit on one short line. `-c` means "create".

**Status messages**
- `Untracked files`: Git sees the file, but I have not added it.
- `Changes to be committed`: the file is staged but not sealed.
- `nothing to commit, working tree clean`: everything is saved.

### Branches
A branch is a separate line of work. **A new branch starts from the commit I am standing on when I create it.** `git switch -c feature` creates `feature` and moves to it. `git branch` lists branches, and `*` marks the one I am on. `main` is only the name of the first branch (set with `git config --global init.defaultBranch main`); it exists once `git init` creates the repo.

### How to read the graph
`git log --oneline --graph` draws history, newest on top. `*` is a commit, `|` is a line of history, `|\` is where two lines split or join, `|/` is where they meet. The names in brackets, like `(HEAD -> main)` and `(feature)`, show which branch points to which commit. Trust the labels, not left or right position. `HEAD` means where I am standing now.

### Merge: a full example
`main` had one commit, `Add Color`, where `notes.txt` says `color: blue`. Then:
1. I created `feature` and changed the line to `color: green` (commit `Make color green`).
2. I went back to `main` and changed the same line to `color: red` (commit `Make color red`).

Both changed the **same line differently**, so merging causes a **conflict**. I stood on `main` and ran `git merge feature`.

**Where does the conflict appear?** Git edits the file `notes.txt` in my working folder (on the branch I am standing on). It does not create a new file. It writes both versions inside it:
```
<<<<<<< HEAD
color: red
=======
color: green
>>>>>>> feature
```
Above `=======` is my current branch (`HEAD` is `main`). Below it is the branch I am merging in (`feature`). Blue is gone because both branches replaced it. I kept red, deleted the three marker lines, and ran:
```
git add notes.txt
git commit -m "merge feature keep red"
```
My real graph afterwards:
```
*   dd55153 (HEAD -> main) merge feature keep red   <- extra "merge commit"
|\
| * 40f4086 (feature) Make color green
* | b57aa11 Make color red
|/
* 1684314 Add Color
```
- Only `main` changed. `feature` still says green and still points to `40f4086`. A merge changes only the branch I am standing on.
- Old commits are untouched. Merge adds one new commit that ties the two lines together.
- Only two branches exist. The merge commit is a commit, not a branch.

### Rebase: a full example
`main` was at `dd55153`. I created `feature2` from there and made `size.txt` with `size: small` (commit `Add size small`). Back on `main` I made `size.txt` with `size: large` (commit `Add size large`). Both made the same file differently.
```
              Add size small   (feature2)
             /
dd55153 ----+
             \
              Add size large   (main)
```
I stood on `feature2` and ran `git rebase main`. Git lifts my commit off, moves my branch to the newest commit of `main`, then puts my commit back on top. The file clashed, so a conflict came. During a rebase, `HEAD` (above `=======`) is the branch I am rebasing **onto** (`large`), and below is **my own commit** (`small`). I kept one line, removed the markers and ran:
```
git add size.txt
git rebase --continue
```
My real graph afterwards:
```
* d952062 (HEAD -> feature2) Add size small
* 36863c7 (main) Add size large
*   dd55153 merge feature keep red
```
- One straight line. No fork and no extra merge commit.
- `Add size small` now has a new code (`d952062`). The change is the same, but its parent changed, so Git re-created the commit.
- `main` did not move. Only `feature2` changed.
- `[detached HEAD ...]` appears during a rebase. It is temporary and ends when the rebase finishes.

### Merge vs rebase, same situation side by side
If I had merged `feature2` into `main` instead, the graph would look like this:
```
*   a1b2c3d (HEAD -> main) Merge feature2     <- extra commit
|\
| * 9f8e7d6 (feature2) Add size small
* | 36863c7 Add size large
|/
* dd55153 merge feature keep red
```
The final file content is the same either way. Only the shape of history differs.

| | Merge | Rebase |
|---|---|---|
| Extra commit | Yes (merge commit) | No |
| Shape | Fork and join (`\|\` and `\|/`) | One straight line |
| My commits | Unchanged | Re-created with new codes |
| Use when | Branch is shared, or I want the true story | My own branch, to keep history clean |

If I see `|\` and `|/` in the graph, a merge happened. A single column of `*` means straight history.

### When does a conflict happen?
- Same line changed **differently** in two branches: conflict.
- Same line changed to **exactly the same** text: no conflict.
- Different lines or places changed: Git joins them automatically.

### Fixing mistakes
- **Unsaved changes:** `git stash` puts them in a drawer and the file returns to the last commit. `git stash list` shows the drawer, `git stash pop` brings the changes back, `git restore file` throws unsaved changes away. Stash only works for changes that are not committed yet.
- **Undo the last commit but keep my work:** `git reset --soft HEAD~1`. `HEAD~1` means one commit before where I am. The commit leaves the log, the file stays staged.
- **Find a lost commit:** `git reflog` lists every place `HEAD` has been, with codes. To bring one back safely: `git switch -c recovered <code>` (use a real code from the reflog). That makes a new branch at that commit, and the commit then shows in `git log`, not in `git status` (status only shows unsaved changes).
- **Undo a commit safely:** `git revert HEAD` makes a new commit that does the opposite of the last one. The log then shows `Revert "Add bad line"` above `Add bad line`, and both stay in history.
- **Reset vs revert:** reset moves history backwards as if the commit never happened (like erasing pencil), only for my own local work. Revert adds a new commit that cancels the old one (like writing "cancelled" in pen), safe for shared work because nobody's history breaks.

---

## Part 7: Putting the code on GitHub

`git commit` saves only on my computer. GitHub is a website that keeps an online copy. Sending commits there is called a **push**.

1. Create an **empty** repository on GitHub (do not add a README, .gitignore or license).
2. Create a Personal Access Token (it works like a password for Git): GitHub, Settings, Developer settings, Personal access tokens, Tokens (classic), scope `repo`. Never share it or write it in a file.
3. Run:
```
git remote add origin https://github.com/<username>/devops-capstone.git
git push -u origin main
```
`origin` is the nickname for the GitHub copy. `-u` means later I can just type `git push`. When Git asks for a password, paste the token (nothing shows on screen, that is normal).

Never commit keys, tokens or secrets. `.gitignore` lists what Git must ignore:
```
*.pem
.env
*.tar.gz
```

---

## If I forget my Ubuntu password
In Windows PowerShell run `wsl -d Ubuntu -u root`, then `passwd jawed`, type the new password myself, then `exit`. Use `-d Ubuntu`, because plain `wsl -u root` may open a different Linux (like docker-desktop).

## My mistakes and what they taught me
- `chmod =x` removed read and write too. Use `+x`.
- `cd` failed on a folder with no `x` permission.
- Typing `password` instead of `passwd` gives "command not found".
- A new branch starts from the commit I am standing on.
- A commit is saved on my laptop only. It is not on GitHub until I push.

## Day 1 result
Three working scripts, one cron job, a Git repo with merge and rebase practice, and this README.
