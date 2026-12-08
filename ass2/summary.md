Let's move to **Assignment 2: Advanced Shell Scripting**.

I checked your uploaded DevOps Lab Book. Assignment 2 contains **10 practicals on page 6, 7 and 8**. We'll follow the exact questions from your college lab manual.&#x20;

DevOps-LabBook 25-26(5).pdf

We'll use your Ubuntu AWS EC2 instance, just like Assignment 1.

### **Our approach**

- Simple scripts, beginner-friendly.
- No unnecessary complexity.
- Commands to create, execute and test each script.
- Short explanations of important commands.

# **Assignment 2 – Advanced Shell Scripting**

## **Q1. Backup a directory with a timestamp**

**Aim:** Back up `/home/user/data` into `/backup` using a timestamped folder.

**Understanding:** We will copy a directory and create a new backup folder with the current date and time.

**Step 1: Create the script**

```
nano q1.sh
```

**Step 2: Write the code**

```

#!/bin/bash

SOURCE="/home/ubuntu/data"
DESTINATION="/backup"
DATE=$(date +%Y-%m-%d_%H-%M-%S)

mkdir -p "$DESTINATION/$DATE"

cp -r "$SOURCE" "$DESTINATION/$DATE"

echo "Backup completed on $DATE"

```

**Step 3: Create sample data and execute**

```
mkdir -p /home/ubuntu/data
echo "Hello Backup" > /home/ubuntu/data/file.txt

chmod +x q1.sh
sudo ./q1.sh
```

Check backup:

```
sudo ls -R /backup
```

**Important commands:**

| Command    | Meaning                      |
| ---------- | ---------------------------- |
| `date`     | Gets current date and time   |
| `mkdir -p` | Creates directory            |
| `cp -r`    | Copies directory recursively |
| `echo`     | Displays message             |

Note: We use `/home/ubuntu` instead of `/home/user` because your EC2 username is `ubuntu`. We use `sudo` because `/backup` is a root-level directory.

## **Q2. Check disk usage and warn if it exceeds 80%**

**Aim:** Check disk usage of all partitions and display a warning if usage exceeds 80%.

**Step 1: Create script**

```
nano q2.sh
```

**Step 2: Code**

```

#!/bin/bash

THRESHOLD=80

df -hP | awk 'NR>1 {print $5, $6}' |
while read usage partition
do
    usage=${usage%\%}

    if [ "$usage" -gt "$THRESHOLD" ]
    then
        echo "WARNING: $partition disk usage is $usage%"
    else
        echo "$partition disk usage is normal: $usage%"
    fi
done

```

**Step 3: Execute**

```
chmod +x q2.sh
./q2.sh
```

**Important commands:**

| Command       | Meaning                   |
| ------------- | ------------------------- |
| `df`          | Displays disk space       |
| `-h`          | Human-readable format     |
| `-P`          | Consistent output format  |
| `awk`         | Extracts required columns |
| `NR>1`        | Skips first/header line   |
| `${usage%\%}` | Removes `%` symbol        |
| `-gt`         | Greater than comparison   |

Example output:

```
/dev/root disk usage is normal: 35%
```

## **Q3. Check Jenkins service and start it if stopped**

**Aim:** Check whether Jenkins is running. If it is not running, start the service.

**Step 1: Create script**

```
nano q3.sh
```

**Step 2: Code**

```

#!/bin/bash

SERVICE="jenkins"

if systemctl is-active --quiet "$SERVICE"
then
    echo "Jenkins is already running"
else
    echo "Jenkins is not running"
    sudo systemctl start "$SERVICE"

    echo "Jenkins service started"
fi

```

**Step 3: Execute**

```
chmod +x q3.sh
./q3.sh
```

Check service:

```
sudo systemctl status jenkins
```

**Important commands:**

| Command     | Meaning                  |
| ----------- | ------------------------ |
| `systemctl` | Manages system services  |
| `is-active` | Checks service status    |
| `--quiet`   | Hides command output     |
| `start`     | Starts service           |
| `status`    | Displays service details |

**Note:** If Jenkins is not installed, the script cannot start it. You need to install Jenkins first.

## **Q4. Check Google connectivity and save result in a file**

**Aim:** Check whether `google.com` is reachable and store the result in `ping_results.log`.

**Step 1: Create script**

```
nano q4.sh
```

**Step 2: Code**

```

#!/bin/bash

HOST="google.com"
OUTPUT_FILE="ping_results.log"

if ping -c 1 "$HOST" > /dev/null 2>&1
then
    echo "$HOST is reachable"
    echo "$HOST is reachable at $(date)" >> "$OUTPUT_FILE"
else
    echo "$HOST is not reachable"
    echo "$HOST is not reachable at $(date)" >> "$OUTPUT_FILE"
fi

cat "$OUTPUT_FILE"

```

**Step 3: Execute**

```
chmod +x q4.sh
./q4.sh
```

**Important commands:**

- `ping` – Checks network connectivity.
- `-c 1` – Sends one packet.
- `/dev/null` – Discards output.
- `2>&1` – Discards error messages too.
- `>>` – Appends result to file.

## **Q5. Backup MySQL database with timestamp**

**Aim:** Back up a database named `school` into `/backups` using `mysqldump`. The script should ask for the database password.

**Step 1: Create script**

```
nano q5.sh
```

**Step 2: Code**

```

#!/bin/bash

DB_NAME="school"
BACKUP_DIR="/backups"
DATE=$(date +%Y-%m-%d_%H-%M-%S)

sudo mkdir -p "$BACKUP_DIR"

mysqldump -u root -p "$DB_NAME" > "$BACKUP_DIR/$DB_NAME-$DATE.sql"

if [ $? -eq 0 ]
then
    echo "Database backup completed: $BACKUP_DIR/$DB_NAME-$DATE.sql"
else
    echo "Database backup failed"
fi

```

**Step 3: Execute**

```
chmod +x q5.sh
./q5.sh
```

It will ask:

```
Enter password:
```

Enter your MySQL root password.

Check backup:

```
sudo ls /backups
```

**Important commands:**

| Command     | Meaning                          |
| ----------- | -------------------------------- |
| `mysqldump` | Exports MySQL database           |
| `-u root`   | Uses root database user          |
| `-p`        | Prompts for password             |
| `>`         | Saves output to a file           |
| `$?`        | Exit status of previous command  |
| `-eq 0`     | Checks whether command succeeded |

**Note:** This requires MySQL/MariaDB client tools, a running database server, and a `school` database. If your EC2 doesn't have MySQL installed, this practical needs additional setup.

## **Q6. Store system uptime with timestamp**

**Aim:** Store system uptime in `system_uptime.log` and append the current timestamp to each entry.

**Step 1: Create script**

```
nano q6.sh
```

**Step 2: Code**

```

#!/bin/bash

echo "$(date) - $(uptime -p)" >> system_uptime.log

echo "Uptime saved successfully"

cat system_uptime.log

```

**Step 3: Execute**

```
chmod +x q6.sh
./q6.sh
```

Example output:

```
Tue Dec 8 10:30:00 UTC 2026 - up 2 hours, 15 minutes
```

Run multiple times to append multiple entries.

**Important commands:**

- `uptime` – Displays system uptime.
- `-p` – Human-readable uptime.
- `>>` – Appends information to file.
- `date` – Displays timestamp.

## **Q7. Display all TCP and UDP listening ports with processes**

**Aim:** Display all listening TCP and UDP ports along with their associated processes.

**Step 1: Create script**

```
nano q7.sh
```

**Step 2: Code**

```

#!/bin/bash

echo "TCP and UDP Listening Ports"

sudo ss -tulnp

```

**Step 3: Execute**

```
chmod +x q7.sh
./q7.sh
```

**Important commands:**

| Command | Meaning                                                |
| ------- | ------------------------------------------------------ |
| `ss`    | Displays socket information                            |
| `-t`    | TCP connections                                        |
| `-u`    | UDP connections                                        |
| `-l`    | Listening ports                                        |
| `-n`    | Numeric IP addresses and ports                         |
| `-p`    | Displays associated processes                          |
| `sudo`  | Allows process details to be displayed where permitted |

Example:

```
Netid  State   Local Address:Port
tcp    LISTEN  0.0.0.0:22
tcp    LISTEN  0.0.0.0:80
```

**Note:** Your lab manual mentions `netstat -tuln`. We are using `ss -tulnp` because it is the modern alternative and also displays process information.

## **Q8. Update and clean system packages**

**Aim:** Update package lists, upgrade installed packages, remove unnecessary packages and clean cache.

**Step 1: Create script**

```
nano q8.sh
```

**Step 2: Code**

```

#!/bin/bash

echo "Updating package list..."
sudo apt-get update

echo "Upgrading installed packages..."
sudo apt-get upgrade -y

echo "Removing unnecessary packages..."
sudo apt-get autoremove -y

echo "Cleaning package cache..."
sudo apt-get clean

echo "System packages updated and cleaned up"

```

**Step 3: Execute**

```
chmod +x q8.sh
./q8.sh
```

**Important commands:**

| Command                 | Meaning                         |
| ----------------------- | ------------------------------- |
| `apt-get update`        | Updates package lists           |
| `apt-get upgrade -y`    | Upgrades installed packages     |
| `apt-get autoremove -y` | Removes unnecessary packages    |
| `apt-get clean`         | Cleans downloaded package cache |
| `-y`                    | Automatically answers yes       |

**Note:** This changes your EC2 system packages. Run it when you have time and avoid interrupting the upgrade.

## **Q9. Check response time of URLs using curl**

**Aim:** Check response times of:

- `https://example.com`
- `https://google.com`

Display the response time in seconds.

**Step 1: Create script**

```
nano q9.sh
```

**Step 2: Code**

```

#!/bin/bash

URLS=("https://example.com" "https://google.com")

for URL in "${URLS[@]}"
do
    RESPONSE_TIME=$(curl -o /dev/null -s -w '%{time_total}' "$URL")

    echo "Response time for $URL: $RESPONSE_TIME seconds"
done

```

**Step 3: Execute**

```
chmod +x q9.sh
./q9.sh
```

Example output:

```
Response time for https://example.com: 0.245 seconds
Response time for https://google.com: 0.382 seconds
```

**Important commands:**

| Command        | Meaning                     |
| -------------- | --------------------------- |
| `URLS=(...)`   | Creates an array            |
| `for`          | Iterates through URLs       |
| `curl`         | Makes HTTP requests         |
| `-o /dev/null` | Discards downloaded content |
| `-s`           | Silent mode                 |
| `-w`           | Displays specified output   |
| `time_total`   | Total response time         |

If curl is missing:

```
sudo apt install curl -y
```

## **Q10. Display top 10 memory-consuming processes**

**Aim:** Display the 10 processes consuming the highest memory.

**Step 1: Create script**

```
nano q10.sh
```

**Step 2: Code**

```

#!/bin/bash

echo "Top 10 Memory Consuming Processes"

ps aux --sort=-%mem | head -n 11

```

**Step 3: Execute**

```
chmod +x q10.sh
./q10.sh
```

**Important commands:**

| Command        | Meaning                                      |
| -------------- | -------------------------------------------- |
| `ps`           | Displays running processes                   |
| `aux`          | Displays processes of all users with details |
| `--sort=-%mem` | Sorts by memory usage, highest first         |
| `head`         | Displays first lines                         |
| `-n 11`        | Displays header + 10 processes               |

# **Assignment 2 – Completion checklist**

Here is your practical tracker.

**Practical progress**

# **0/10**

Q1 – Directory backup with timestamp

Q2 – Disk usage monitoring

Q3 – Jenkins service monitoring

Q4 – Network availability logging

Q5 – MySQL database backup

Q6 – System uptime logging

Q7 – TCP and UDP listening ports

Q8 – System package updates

Q9 – URL response time using curl

Q10 – Top 10 memory-consuming processes

## **Quick revision – What you learned**

| Topic              | Commands              |
| ------------------ | --------------------- |
| Backup             | `cp`, `mkdir`, `date` |
| Disk monitoring    | `df`, `awk`           |
| Service management | `systemctl`           |
| Networking         | `ping`, `ss`          |
| Database backup    | `mysqldump`           |
| System monitoring  | `uptime`, `ps`        |
| Package management | `apt-get`             |
| Web monitoring     | `curl`                |

**My suggestion:** Start executing Q1 to Q4 first. Then do Q5 (MySQL), which requires additional setup if MySQL isn't installed on EC2. Q6 to Q10 are relatively straightforward.

One important thing: You don't need to create all 10 scripts in one sitting. Complete and test each one before moving to the next.

Let's get Assignment 2 completed!
