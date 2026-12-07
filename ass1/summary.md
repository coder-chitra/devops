Great! Let's complete **Q2 to Q10** with simple Bash scripts. You can directly create these files on your Ubuntu EC2 instance.

# **Q2. Multiplication tables using nested loops**

**Aim:** Generate multiplication tables from 1 to 5, each up to 10. Save output in a file and display it.

Create file:

```
nano q2.sh
```

```

#!/bin/bash

for i in {1..5}
do
    echo "Table of $i" >> table.txt

    for j in {1..10}
    do
        echo "$i x $j = $((i*j))" >> table.txt
    done

    echo "" >> table.txt
done

cat table.txt

```

Run:

```
chmod +x q2.sh
./q2.sh
```

**Important concepts:**

- `for` – repeats statements.
- Nested loop – loop inside another loop.
- `$((i*j))` – performs multiplication.
- `>>` – appends output to a file.
- `cat` – displays file contents.

# **Q3. Search .txt files and count error lines**

**Aim:** Search all `.txt` files in a directory and its subdirectories. Count lines containing the word `error` and save the results in a report.

Create:

```
nano q3.sh
```

```

#!/bin/bash

directory=$1
report="error_report.txt"

echo "Error Report" > "$report"

find "$directory" -type f -name "*.txt" | while read file
do
    count=$(grep -ic "error" "$file")
    echo "$file : $count errors" >> "$report"
done

cat "$report"

```

Run:

```
chmod +x q3.sh
./q3.sh /home/ubuntu
```

**Important concepts:**

- `$1` – first command-line argument.
- `find` – searches files recursively.
- `-type f` – selects files.
- `grep` – searches for matching text.
- `-i` – ignores uppercase/lowercase differences.
- `-c` – counts matching lines.
- `while read` – processes files one by one.

# **Q4. Check network availability using ping**

**Aim:** Accept a hostname or IP address, check connectivity, and save success or failure messages with timestamps.

Create:

```
nano q4.sh
```

```

#!/bin/bash

read -p "Enter hostname or IP: " host

filename="network_log.txt"
timestamp=$(date)

if ping -c 1 -W 2 "$host" > /dev/null 2>&1
then
    echo "SUCCESS: $host is reachable at $timestamp" >> "/home/$USER/$filename"
else
    echo "FAILURE: $host is unreachable at $timestamp" >> "/home/$USER/$filename"
fi

cat "/home/$USER/$filename"

```

Run:

```
chmod +x q4.sh
./q4.sh
```

Try entering:

```
google.com
```

**Important concepts:**

- `read` – accepts user input.
- `ping` – checks network connectivity.
- `-c 1` – sends one packet.
- `if/else` – checks the condition.
- `date` – gets timestamp.
- `>>` – appends the result to the log file.

# **Q5. Monitor CPU usage using top**

**Aim:** Monitor CPU usage for a specified number of iterations.

Conditions:

- Below 10% → skip logging using `continue`.
- Above 90% → stop monitoring using `break`.
- Otherwise → log CPU usage.

Create:

```
nano q5.sh
```

```

#!/bin/bash

read -p "Enter number of iterations: " n

for ((i=1; i<=n; i++))
do
    cpu=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}')
    cpu=${cpu%%%}

    if (( $(echo "$cpu < 10" | bc -l) ))
    then
        continue
    fi

    if (( $(echo "$cpu > 90" | bc -l) ))
    then
        break
    fi

    echo "Iteration $i : CPU Usage = $cpu%" >> cpu_log.txt
done

cat cpu_log.txt

```

Run:

```
chmod +x q5.sh
./q5.sh
```

If `bc` is not installed:

```
sudo apt install bc -y
```

**Important concepts:**

- `top` – displays system resource usage.
- `awk` – extracts CPU usage.
- `bc -l` – compares decimal numbers.
- `continue` – skips current iteration.
- `break` – exits the loop.
- `for` – repeats monitoring.

# **Q6. Extract IP addresses, timestamps and errors using regular expressions**

**Aim:** Process a log file and extract valid IP addresses, date-time stamps and error messages.

Create a sample log file:

```
nano sample.log
```

Add:

```
192.168.1.10 2026-12-08 10:30:00 ERROR: Server failed
256.300.1.2 2026-12-08 10:31:00 ERROR: Invalid IP
10.0.0.5 2026-12-08 10:32:00 ERROR: Connection timeout
```

Now create the script:

```
nano q6.sh
```

```

#!/bin/bash

echo "Extracted Log Information"

grep -E '([0-9]{1,3}\.){3}[0-9]{1,3}' sample.log |
while read line
do
    ip=$(echo "$line" | awk '{print $1}')

    if [[ $ip =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]
    then
        valid=1

        for part in ${ip//./ }
        do
            if (( part > 255 ))
            then
                valid=0
            fi
        done

        if (( valid == 1 ))
        then
            echo "$line"
        fi
    fi
done

```

Run:

```
chmod +x q6.sh
./q6.sh
```

**Expected output:**

```
Extracted Log Information
192.168.1.10 2026-12-08 10:30:00 ERROR: Server failed
10.0.0.5 2026-12-08 10:32:00 ERROR: Connection timeout
```

**Important concepts:**

- `grep -E` – searches using regular expressions.
- `[0-9]` – matches digits.
- `{1,3}` – matches 1 to 3 digits.
- `awk` – extracts the IP address.
- `=~` – checks a regular expression.
- `> 255` – validates IP octets.

# **Q7. Check whether a number is prime using a function**

**Aim:** Create a function that checks whether a given number is prime.

Create:

```
nano q7.sh
```

```

#!/bin/bash

check_prime()
{
    num=$1

    if (( num <= 1 ))
    then
        echo "$num is not prime"
        return
    fi

    for ((i=2; i*i<=num; i++))
    do
        if (( num % i == 0 ))
        then
            echo "$num is not prime"
            return
        fi
    done

    echo "$num is prime"
}

read -p "Enter a number: " n

check_prime "$n"

```

Run:

```
chmod +x q7.sh
./q7.sh
```

Example:

```
Enter a number: 7
7 is prime
```

**Important concepts:**

- `function` – reusable block of code.
- `$1` – value passed to function.
- `%` – modulus (remainder).
- `return` – exits the function.
- Prime number – divisible only by 1 and itself.

# **Q8. Monitor directory size**

**Aim:** Check whether a directory exceeds 500 MB. If it does, save a warning with its size and timestamp.

Create:

```
nano q8.sh
```

```

#!/bin/bash

read -p "Enter directory path: " dir

size=$(du -sm "$dir" | awk '{print $1}')

if (( size > 500 ))
then
    echo "WARNING: Directory size is ${size}MB at $(date)" >> "/home/$USER/size_log.txt"
else
    echo "Directory size is normal: ${size}MB"
fi

```

Run:

```
chmod +x q8.sh
./q8.sh
```

**Important concepts:**

- `du` – checks directory disk usage.
- `-s` – displays total size only.
- `-m` – displays size in MB.
- `awk` – extracts the size.
- `if` – checks whether size exceeds 500 MB.

# **Q9. Calculate average salary using AWK**

**Aim:** Given a CSV file, calculate average salary department-wise and identify employees who have worked for more than 5 years.

Create CSV file:

```
nano employees.csv
```

Add:

```
Name,Department,Salary,JoinDate
Rahul,IT,50000,2019-01-10
Priya,HR,40000,2023-01-10
Amit,IT,60000,2018-05-15
Sneha,HR,45000,2019-03-20
```

Create script:

```
nano q9.sh
```

```

#!/bin/bash

echo "Average Salary by Department:"

awk -F',' '
NR>1 {
    total[$2] += $3
    count[$2]++
}
END {
    for (dept in total)
        print dept, "Average Salary:", total[dept]/count[dept]
}
' employees.csv

echo ""
echo "Employees working more than 5 years:"

awk -F',' -v current="$(date +%s)" '
NR>1 {
    cmd = "date -d \"" $4 "\" +%s"
    cmd | getline join
    close(cmd)

    years = (current-join)/(365*24*60*60)

    if (years > 5)
        print $1, $2, $4
}
' employees.csv

```

Run:

```
chmod +x q9.sh
./q9.sh
```

**Important concepts:**

- `awk` – processes CSV data.
- `-F','` – uses comma as separator.
- `NR>1` – skips the header.
- `total[$2]` – stores department-wise salary totals.
- `count[$2]` – counts employees in each department.
- `END` – executes after processing all records.
- `date +%s` – converts dates into timestamps.

# **Q10. Automated incremental backup using tar and cron**

**Aim:** Back up files modified in the last 24 hours, schedule the backup daily at 1 AM, and log failures.

Create:

```
nano q10.sh
```

```

#!/bin/bash

SOURCE="/home/ubuntu/mydata"
BACKUP="/home/ubuntu/backups"
LOG="/home/userlog"

mkdir -p "$BACKUP"

TEMP=$(mktemp)

find "$SOURCE" -type f -mmin -1440 > "$TEMP"

if tar -czf "$BACKUP/backup_$(date +%F).tar.gz" -T "$TEMP"
then
    echo "Backup successful at $(date)"
else
    echo "Backup failed at $(date)" >> "$LOG"
fi

rm -f "$TEMP"

```

Run:

```
chmod +x q10.sh
```

Create folders:

```
mkdir -p ~/mydata ~/backups
```

Test the script:

```
./q10.sh
```

Check backup:

```
ls ~/backups
```

**Schedule using cron at 1 AM daily:**

Open cron editor:

```
crontab -e
```

Add this line:

```
0 1 * * * /bin/bash /home/ubuntu/q10.sh
```

Save and exit.

Check cron:

```
crontab -l
```

**Important concepts:**

- `tar` – creates archives.
- `-c` – creates archive.
- `-z` – compresses using gzip.
- `-f` – specifies archive filename.
- `find` – finds files.
- `-mmin -1440` – files modified in the last 24 hours.
- `cron` – schedules automatic tasks.
- `0 1 * * *` – runs daily at 1:00 AM.
- `>>` – appends errors to the log.

# **Final execution checklist**

Use this to track your assignment:

**Assignment progress**

# **1/10**

Q1 – Date, time, user and shell

Q2 – Multiplication tables

Q3 – Find .txt files and count errors

Q4 – Network availability using ping

Q5 – CPU monitoring

Q6 – Log extraction using regex

Q7 – Prime number using function

Q8 – Directory size monitoring

Q9 – CSV processing using AWK

Q10 – Automated backup using tar and cron

**One important note:** Q5 and Q6 have some system/log-format dependencies, and Q10 assumes your source directory exists. Test each script before submitting.

My suggestion: Complete Q2–Q4 first. They are straightforward and will help you understand loops, files, conditions and commands before moving to advanced questions.
