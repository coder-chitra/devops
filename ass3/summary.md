Let's start **Assignment 3: Networking & Network Programming**.

I checked your college DevOps Lab Book (pages 10–11). Assignment 3 contains **5 practicals** covering uptime monitoring, Python socket programming (TCP and UDP), FTP and SCP.&#x20;

DevOps-LabBook 25-26(5).pdf

We'll use:

- **AWS EC2 Ubuntu:** For Q1, Q2 and Q3.
- **Your local Windows machine:** For Q4 and Q5.
- **Python:** For TCP, UDP and FTP programming.

Don't worry. I'll keep the code beginner-friendly and explain only the important concepts.

# **Assignment 3 – Networking & Network Programming**

## **Q1. Monitor system uptime and store it in a TSV file**

**Aim:** Create a shell script that:

1. Continuously monitors system uptime.
2. Saves data in `uptime_data.tsv`.
3. Updates every 5 minutes.
4. Arranges entries in descending order of timestamp (latest first).

### **Step 1: Create script on EC2**

```
nano q1.sh
```

### **Step 2: Write the code**

```

#!/bin/bash

FILE="$HOME/uptime_data.tsv"

touch "$FILE"

while true
do
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
    UPTIME=$(uptime -p)

    TEMP=$(mktemp)

    echo -e "Timestamp\tUptime" > "$TEMP"
    echo -e "$TIMESTAMP\t$UPTIME" >> "$TEMP"

    if [ -s "$FILE" ]
    then
        tail -n +2 "$FILE" >> "$TEMP"
    fi

    mv "$TEMP" "$FILE"

    echo "Uptime recorded: $TIMESTAMP"

    sleep 300
done

```

### **Step 3: Execute**

```
chmod +x q1.sh
./q1.sh
```

You'll see:

```
Uptime recorded: 2026-12-08 10:00:00
```

Wait 5 minutes and another entry will be added.

To check the file, open another EC2 terminal:

```
cat ~/uptime_data.tsv
```

Example:

```
Timestamp               Uptime
2026-12-08 10:05:00     up 2 hours, 10 minutes
2026-12-08 10:00:00     up 2 hours, 5 minutes
```

Press `Ctrl + C` to stop the script.

### **Understand the important commands**

| Command      | Meaning                             |
| ------------ | ----------------------------------- |
| `while true` | Runs continuously                   |
| `date`       | Gets current timestamp              |
| `uptime -p`  | Gets system uptime                  |
| `mktemp`     | Creates temporary file              |
| `tail -n +2` | Reads old data without header       |
| `mv`         | Replaces old file with updated file |
| `sleep 300`  | Waits 300 seconds (5 minutes)       |

**What is TSV?**

TSV means Tab-Separated Values.

CSV uses commas, whereas TSV uses tabs to separate columns.

## **Q2. TCP socket-based client-server program using Python**

**Aim:**

Create a TCP server on AWS EC2 that reads `uptime_data.tsv`.

Create a client on your local machine that connects to EC2 and fetches the latest uptime information.

[Information Technology: Transfer Control Protocol (TCP) Socket Programming](https://images.openai.com/static-rsc-4/FCR6LZnYxpmeZvOfoTr-p1TZZkuNqAjo6CU3zhzeDRzzmUesdWjaQ07hYBRLLU4nPabOIcMb-15fxGV3mUUSUyOKjn0jZHNCPKhxq3ZlzRxdz_55VnBCHr-5w-qp-r3BWtwQ-kwbj0hMSsjSt1X9JNZwlRtFPGTQ7h7VWcWLiVg?purpose=inline)

[yosafatksatria.blogspot.com](https://yosafatksatria.blogspot.com/2015/02/transfer-control-protocol-tcp-socket.html?utm_source=chatgpt.com)

**How it works:**

1. Server runs on EC2.
2. Client connects to the server.
3. Server reads the latest uptime from TSV.
4. Server sends the information.
5. Client displays the result.

### **Part A: Create TCP server on EC2**

Create file:

```
nano tcp_server.py
```

Write:

```
import socketHOST = "0.0.0.0"PORT = 5000server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)server.bind((HOST, PORT))server.listen(5)print("TCP Server is running...")while True:    conn, addr = server.accept()    print("Connected by:", addr)    with open("/home/ubuntu/uptime_data.tsv", "r") as file:        lines = file.readlines()    if len(lines) > 1:        data = lines[1]    else:        data = "No uptime data available"    conn.sendall(data.encode())    conn.close()
```

Run:

```
python3 tcp_server.py
```

Keep this terminal running.

### **Part B: Allow TCP port in AWS**

Go to:

AWS Console → EC2 → Instances → Your Instance → Security → Security Groups → Edit inbound rules.

Add:

| Type       | Port | Source             |
| ---------- | ---- | ------------------ |
| Custom TCP | 5000 | Your public IP /32 |

Don't open this port to everyone unnecessarily.

### **Part C: Create TCP client on your local machine**

Create:

```
nano tcp_client.py
```

Write:

```
import socketHOST = "13.201.191.106"PORT = 5000client = socket.socket(socket.AF_INET, socket.SOCK_STREAM)client.connect((HOST, PORT))data = client.recv(1024)print("Latest Uptime Information:")print(data.decode())client.close()
```

Replace `13.201.191.106` with your EC2 public IP if it changes.

Run:

```
python3 tcp_client.py
```

Example output:

```
Latest Uptime Information:
2026-12-08 10:05:00    up 2 hours, 10 minutes
```

### **Important TCP concepts**

| Term          | Meaning                     |
| ------------- | --------------------------- |
| `socket()`    | Creates network socket      |
| `AF_INET`     | IPv4 addressing             |
| `SOCK_STREAM` | TCP connection              |
| `bind()`      | Binds server to IP and port |
| `listen()`    | Waits for connections       |
| `accept()`    | Accepts client connection   |
| `connect()`   | Client connects to server   |
| `sendall()`   | Sends data                  |
| `recv()`      | Receives data               |
| `close()`     | Closes connection           |

## **Q3. UDP socket-based client-server program using Python**

**Aim:** Create a UDP server on EC2 that reads `uptime_data.tsv` and sends the latest uptime information to a local client.

**TCP vs UDP – What's different?**

- TCP establishes a connection before communication.
- UDP sends messages without establishing a connection.

[TCP vs UDP: Understanding Internet's Delivery Systems](https://images.openai.com/static-rsc-4/aMSiqtPFovjI6c9rz5AI_7tkIRe0nf3crtFJ7ar7S1Y3fxma03PJR714zOBcwACQ6fIQEriCIdvDPhvOVdrfvf43J1cK6mHgHPHpmm3Wi2-E7CQloB2mPbmy1fV4qOVT5FVnJSCc3FTSh12Zy5hK4D59536XuHyhP6Sm5d70vCY?purpose=inline)

[linkedin.com](https://www.linkedin.com/pulse/tcp-vs-udp-understanding-internets-delivery-systems-vikas-kapse-fjohc?utm_source=chatgpt.com)

### **Part A: Create UDP server on EC2**

Create:

```
nano udp_server.py
```

Write:

```
import socketHOST = "0.0.0.0"PORT = 5001server = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)server.bind((HOST, PORT))print("UDP Server is running...")while True:    message, addr = server.recvfrom(1024)    print("Request received from:", addr)    with open("/home/ubuntu/uptime_data.tsv", "r") as file:        lines = file.readlines()    if len(lines) > 1:        data = lines[1]    else:        data = "No uptime data available"    server.sendto(data.encode(), addr)
```

Run:

```
python3 udp_server.py
```

Keep it running.

### **Part B: Allow UDP port in AWS**

In your EC2 Security Group, add:

| Type       | Port | Source             |
| ---------- | ---- | ------------------ |
| Custom UDP | 5001 | Your public IP /32 |

### **Part C: Create UDP client on local machine**

Create:

```
nano udp_client.py
```

Write:

```
import socketHOST = "13.201.191.106"PORT = 5001client = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)client.sendto(b"GET UPTIME", (HOST, PORT))data, addr = client.recvfrom(1024)print("Latest Uptime Information:")print(data.decode())client.close()
```

Replace the IP with your EC2 public IP.

Run:

```
python3 udp_client.py
```

Example output:

```
Latest Uptime Information:
2026-12-08 10:05:00    up 2 hours, 10 minutes
```

### **Important UDP concepts**

| Term         | Meaning                             |
| ------------ | ----------------------------------- |
| `SOCK_DGRAM` | UDP socket                          |
| `bind()`     | Assigns server port                 |
| `recvfrom()` | Receives message and sender address |
| `sendto()`   | Sends message to client             |
| `AF_INET`    | IPv4 addressing                     |

**Remember the difference:**

| TCP                 | UDP                |
| ------------------- | ------------------ |
| `SOCK_STREAM`       | `SOCK_DGRAM`       |
| Connection-oriented | Connectionless     |
| `accept()`          | No accept required |
| `sendall()`         | `sendto()`         |
| `recv()`            | `recvfrom()`       |

## **Q4. FTP-based client-server program using Python**

**Aim:** Create an FTP server and client on your local machine.

The server should provide access to `uptime_data.tsv`, and the client should download the file.

[The Application Layer: Internet’s Postal Service | by Kavyansh Gandhi | Medium](https://images.openai.com/static-rsc-4/Epo4o14hvUUp6iL87n2hUlMMWxUPt-i2CktYSkQrAn91tAM1iTCtn_9mEhbaJSxKwsWQs8Ypfo9vGiJf18xYxyAXLJv8sqtpdPqOZjZ95fRnqiiCcYMqju91WQ7ScvGJz-tIhbbwEhBDvt_QUPQAa7CwD7SRfW8ikCo5GNPEgrY?purpose=inline)

[medium.com](https://medium.com/%40kavyanshgandhi/the-application-layer-internets-postal-service-bdbc7dcd1173?utm_source=chatgpt.com)

**How it works:**

1. FTP server shares a directory containing `uptime_data.tsv`.
2. FTP client connects using username and password.
3. Client downloads the file.

For this practical, we'll use Python's `pyftpdlib` library.

### **Part A: Install FTP library**

On your local machine:

```
pip install pyftpdlib
```

If you're using Windows, run this in CMD or PowerShell.

### **Part B: Create FTP server**

Create:

```
nano ftp_server.py
```

Write:

```
from pyftpdlib.authorizers import DummyAuthorizerfrom pyftpdlib.handlers import FTPHandlerfrom pyftpdlib.servers import FTPServerimport osauthorizer = DummyAuthorizer()folder = os.path.expanduser("~")authorizer.add_user(    "student",    "student123",    folder,    perm="elr")handler = FTPHandlerhandler.authorizer = authorizerserver = FTPServer(("127.0.0.1", 2121), handler)print("FTP Server is running...")server.serve_forever()
```

Run:

```
python ftp_server.py
```

Keep the server running.

### **Part C: Create FTP client**

Open another terminal.

Create:

```
nano ftp_client.py
```

Write:

```
from ftplib import FTPftp = FTP()ftp.connect("127.0.0.1", 2121)ftp.login("student", "student123")print("Connected to FTP Server")with open("downloaded_uptime.tsv", "wb") as file:    ftp.retrbinary(        "RETR uptime_data.tsv",        file.write    )print("File downloaded successfully")ftp.quit()
```

Run:

```
python ftp_client.py
```

Check downloaded file:

```
cat downloaded_uptime.tsv
```

On Windows CMD, use:

```
type downloaded_uptime.tsv
```

**Important:** Make sure `uptime_data.tsv` is present in the home directory shared by the FTP server. If you're running both programs on Windows, place the TSV file in your Windows user folder.

### **Important FTP concepts**

| Term              | Meaning                  |
| ----------------- | ------------------------ |
| FTP               | File Transfer Protocol   |
| `FTP()`           | Creates FTP client       |
| `connect()`       | Connects to FTP server   |
| `login()`         | Authenticates user       |
| `retrbinary()`    | Downloads a file         |
| `RETR`            | FTP download command     |
| `quit()`          | Closes FTP connection    |
| `serve_forever()` | Keeps FTP server running |

Note: This is a local lab demonstration using plain FTP. It is not encrypted, so don't use these credentials or this setup for transferring sensitive information over public networks.

## **Q5. File transfer using SCP commands**

**Aim:** Transfer files and directories between your local machine and AWS EC2 using SCP.

**What is SCP?**

SCP stands for Secure Copy Protocol. It transfers files securely between two computers using SSH.

For this practical:

- Local machine = Your Windows computer.
- Remote machine = Your Ubuntu EC2 instance.
- Authentication = Your `mykey.pem` file.

[File transfer between EC2 to EC2 and EC2 to Local PC | by Sagnikmukherjee | Apr, 2026 | Medium](https://images.openai.com/static-rsc-4/yEQNF6eIBYWthqc0MbaZG3in5sgjOsBgmid4iH8f9Cj6urc0f8djyHiaRBy-WMPdXnSytBps9tF-LKH-hHy_cM3iOMDd6SXEC6xYRdPJE5Bdc2yPFHcotyzBvU9qAbP1r03D97xbZpW_zHGZxbwmtiE8lZVJvTBb4qLwF5XyKaw?purpose=inline)

[medium.com](https://medium.com/%40sagnikmukherjee104/file-transfer-between-ec2-to-ec2-and-ec2-to-local-pc-50b8b08044a1?utm_source=chatgpt.com)

### **Before starting**

Open your local Windows CMD or PowerShell in the directory containing `mykey.pem`.

We'll use:

```
EC2 IP: ec2-13-201-191-106.ap-south-1.compute.amazonaws.com
Username: ubuntu
Key: mykey.pem
```

### **I. Copy example.txt from EC2 to local machine**

```
scp -i "mykey.pem" ubuntu@ec2-13-201-191-106.ap-south-1.compute.amazonaws.com:/home/ubuntu/example.txt C:/local_backup/
```

Meaning: Downloads `example.txt` from EC2 to your local backup folder.

### **II. Copy multiple files from EC2 to local machine**

```
scp -i "mykey.pem" ubuntu@ec2-13-201-191-106.ap-south-1.compute.amazonaws.com:/home/ubuntu/files/file1.txt ubuntu@ec2-13-201-191-106.ap-south-1.compute.amazonaws.com:/home/ubuntu/files/file2.txt ubuntu@ec2-13-201-191-106.ap-south-1.compute.amazonaws.com:/home/ubuntu/files/file3.txt C:/local_files/
```

Meaning: Downloads three files from EC2 to your local folder.

### **III. Copy entire directory from EC2 to local machine**

```
scp -r -i "mykey.pem" ubuntu@ec2-13-201-191-106.ap-south-1.compute.amazonaws.com:/var/www C:/web_backup/
```

Meaning: Copies the complete `/var/www` directory.

`-r` means recursive copying.

### **IV. Transfer report.csv from local machine to EC2**

```
scp -i "mykey.pem" C:/local_reports/report.csv ubuntu@ec2-13-201-191-106.ap-south-1.compute.amazonaws.com:/home/ubuntu/reports/
```

Meaning: Uploads `report.csv` from your computer to EC2.

### **V. Transfer multiple PDF files from local machine to EC2**

```
scp -i "mykey.pem" C:/documents/doc1.pdf C:/documents/doc2.pdf C:/documents/doc3.pdf ubuntu@ec2-13-201-191-106.ap-south-1.compute.amazonaws.com:/home/ubuntu/docs/
```

Meaning: Uploads three PDF files to the EC2 docs directory.

### **VI. Transfer entire images directory to EC2**

```
scp -r -i "mykey.pem" C:/images ubuntu@ec2-13-201-191-106.ap-south-1.compute.amazonaws.com:/home/ubuntu/media/
```

Meaning: Uploads the complete images directory.

### **VII. Transfer large file using compression**

```
scp -C -i "mykey.pem" C:/largefile.zip ubuntu@ec2-13-201-191-106.ap-south-1.compute.amazonaws.com:/home/ubuntu/
```

Meaning: Uses compression during file transfer.

`-C` enables compression.

### **VIII. Preserve file permissions during directory transfer**

```
scp -rp -i "mykey.pem" C:/project ubuntu@ec2-13-201-191-106.ap-south-1.compute.amazonaws.com:/home/ubuntu/
```

Meaning:

- `-r` = Recursive directory transfer.
- `-p` = Preserves modification times and file permission modes.

### **IX. Use verbose mode for troubleshooting**

```
scp -v -i "mykey.pem" C:/report.txt ubuntu@ec2-13-201-191-106.ap-south-1.compute.amazonaws.com:/home/ubuntu/
```

Meaning: Displays detailed information about the transfer process.

### **Important SCP flags**

| Flag | Meaning                               |
| ---- | ------------------------------------- |
| `-i` | Specifies private key                 |
| `-r` | Copies directories recursively        |
| `-C` | Enables compression                   |
| `-p` | Preserves permissions and timestamps  |
| `-v` | Verbose output (detailed information) |

**Important:** Create the destination folders before transferring files. For example, run this on EC2:

```
mkdir -p ~/reports ~/docs ~/media
```

Also, run all the above SCP commands from your local machine, not inside the EC2 terminal.

# **Assignment 3 – Completion checklist**

**Practical progress**

# **0/5**

Q1 – Uptime monitoring using Bash and TSV

Q2 – TCP client-server using Python and EC2

Q3 – UDP client-server using Python and EC2

Q4 – FTP client-server using Python locally

Q5 – SCP file transfer (all 9 operations)

## **What you should understand after this assignment**

| Topic             | Main concept                      |
| ----------------- | --------------------------------- |
| Uptime monitoring | Bash automation                   |
| TCP               | Connection-oriented communication |
| UDP               | Connectionless communication      |
| FTP               | File transfer protocol            |
| SCP               | Secure file transfer using SSH    |

**My recommendation:** Start with Q1 and Q2. Q2 is particularly important because it introduces Python networking, sockets, ports, client-server communication and AWS security groups.

We'll execute everything practically, just like the previous assignments.
