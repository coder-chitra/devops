Let's move to **Assignment 6: Docker Fundamentals**.

I checked your college lab manual (pages 19–21). This assignment has **4 main practicals**:

1. Docker image and container management.
2. Run PostgreSQL using Docker.
3. Create a custom Dockerfile for a Node.js application.
4. Push your Docker image to Docker Hub.&#x20;

   DevOps-LabBook 25-26(5).pdf

We'll use your Ubuntu AWS EC2 instance.

# **First, understand Docker**

Docker allows us to package an application along with its dependencies into a container so it can run consistently on different systems.

Two important terms:

- **Image:** A template used to create containers.
- **Container:** A running instance of an image.

[Docker Architecture Diagram for Web Hosting and Application Development](https://images.openai.com/static-rsc-4/hhPCad5D4VuPqn1SkSothOWVPmdZsdH_5IB5jfXD-5k3nDi-Ho5e9-sJGqSYcMyLklolT5ishAoM3MlCOoWj-Rm4gxvWAWZYccH60c0jC7cZRhYe851GJnexJrvXKYEB7TWXq77nHd5XpXCqOQ0-taM5MYJ4tm3hILr6k1g73h8?purpose=inline)

[in.pinterest.com](https://in.pinterest.com/pin/a-quick-introduction-to-docker-fundamentals-whizlabs-blog--749356825480555664/?utm_source=chatgpt.com)

Check whether Docker is installed:

```
docker --version
```

If Docker is installed, continue. Otherwise, install it using:

```
sudo apt update
sudo apt install docker.io -y
sudo systemctl enable --now docker
```

We'll use `sudo docker` in commands to avoid Docker permission issues.

# **Q1. Manage Docker images and containers**

Your assignment asks us to perform 12 operations (A–L).

## **A. Pull Ubuntu image tagged 20.04**

**Aim:** Download Ubuntu 20.04 image from Docker Hub.

```
sudo docker pull ubuntu:20.04
```

**Meaning:**

- `docker pull` – Downloads an image.
- `ubuntu` – Image name.
- `20.04` – Image version/tag.

## **B. List all available images**

```
sudo docker images
```

Displays all downloaded Docker images.

## **C. Pull Ubuntu image tagged latest**

```
sudo docker pull ubuntu:latest
```

Downloads the latest Ubuntu image.

## **D. Remove Ubuntu 20.04 image**

```
sudo docker rmi ubuntu:20.04
```

Removes the downloaded image.

## **E. Run a container named ubuntu-os in detached and interactive mode**

```
sudo docker run -itd --name ubuntu-os ubuntu:latest
```

**Understand the flags:**

| Flag     | Meaning                    |
| -------- | -------------------------- |
| `-i`     | Interactive mode           |
| `-t`     | Allocates terminal         |
| `-d`     | Detached mode (background) |
| `--name` | Assigns container name     |

## **F. Stop the ubuntu-os container**

```
sudo docker stop ubuntu-os
```

Stops the running container.

## **G. Restart ubuntu-os container**

```
sudo docker start ubuntu-os
```

Starts the stopped container.

## **H. List all containers**

```
sudo docker ps -a
```

- `docker ps` – Shows running containers.
- `-a` – Shows all containers, including stopped ones.

## **I. Create a directory inside ubuntu-os in detached mode**

First, ensure the container is running:

```
sudo docker start ubuntu-os
```

Create directory:

```
sudo docker exec -d ubuntu-os mkdir -p /home/myfolder
```

**Meaning:**

- `docker exec` – Executes a command inside a running container.
- `-d` – Runs the command in detached mode.
- `mkdir` – Creates a directory.

## **J. Check whether the directory was created**

```
sudo docker exec ubuntu-os ls /home
```

Expected output:

```
myfolder
```

## **K. Stop ubuntu-os container**

```
sudo docker stop ubuntu-os
```

## **L. Prune all containers**

```
sudo docker container prune
```

Removes all stopped containers after confirmation.

Q1 completed

**Important:** `docker container prune` deletes all stopped containers, not just `ubuntu-os`. Be careful if you have other containers you need.

# **Q2. Manage PostgreSQL using Docker**

**Aim:** Download PostgreSQL image, create a container, connect to PostgreSQL, create a database, stop and delete the container.

## **A. Pull latest PostgreSQL image**

```
sudo docker pull postgres:latest
```

Downloads PostgreSQL from Docker Hub.

## **B. Create PostgreSQL container**

```
sudo docker run -d \
--name postres-user1 \
-e POSTGRES_USER=postgres \
-e POSTGRES_PASSWORD=postgres123 \
-e POSTGRES_DB=postgres \
postgres:latest
```

**Understand the commands:**

| Command             | Meaning                   |
| ------------------- | ------------------------- |
| `-d`                | Runs in background        |
| `--name`            | Container name            |
| `-e`                | Sets environment variable |
| `POSTGRES_USER`     | Database username         |
| `POSTGRES_PASSWORD` | Database password         |
| `POSTGRES_DB`       | Default database          |

Check container:

```
sudo docker ps
```

## **C. Connect to PostgreSQL inside the container**

```
sudo docker exec -it postres-user1 psql -U postgres
```

You should enter PostgreSQL terminal:

```
postgres=#
```

## **D. Create a new database**

Inside PostgreSQL terminal, execute:

```
CREATE DATABASE school;
```

Check databases:

```
\l
```

Exit PostgreSQL:

```
\q
```

Database created

## **E. Stop PostgreSQL container**

```
sudo docker stop postres-user1
```

## **F. Delete PostgreSQL container**

```
sudo docker rm postres-user1
```

Q2 completed

**Remember:** The database was stored inside the container's writable layer. Removing the container without a volume removes that data too. For this assignment, that's okay because we're demonstrating basic container management.

# **Q3. Create a custom Dockerfile for a Node.js HTTP server**

**Aim:** Create a simple Node.js HTTP server, write a Dockerfile, build an image and run a container.

Let's do this practically.

## **Step 1. Create project directory**

```
mkdir node-docker
cd node-docker
```

## **Step 2. Create Node.js application**

```
nano server.js
```

Write:

```

const http = require('http');

const server = http.createServer((req, res) => {
    res.writeHead(200, {'Content-Type': 'text/plain'});
    res.end('Hello! Node.js Docker Server is Running.');
});

server.listen(3000, () => {
    console.log('Server running on port 3000');
});

```

**Understanding:**

- `http` – Node.js HTTP module.
- `createServer()` – Creates an HTTP server.
- `3000` – Port number.
- `res.end()` – Sends response to the browser.

## **Step 3. Create Dockerfile**

```
nano Dockerfile
```

Write:

```

FROM node:20

WORKDIR /app

COPY server.js .

EXPOSE 3000

CMD ["node", "server.js"]

```

**Understand each Dockerfile instruction:**

| Instruction | Meaning                        |
| ----------- | ------------------------------ |
| `FROM`      | Selects base image             |
| `WORKDIR`   | Sets working directory         |
| `COPY`      | Copies application files       |
| `EXPOSE`    | Documents application port     |
| `CMD`       | Command to run the application |

## **Step 4. Build Docker image**

```
sudo docker build -t my-node-app .
```

Meaning:

- `build` – Builds an image.
- `-t` – Assigns image name.
- `.` – Uses current directory as build context.

Check image:

```
sudo docker images
```

## **Step 5. Run Docker container**

```
sudo docker run -d --name node-container -p 3000:3000 my-node-app
```

**What is&#x20;**`-p 3000:3000`**?**

It maps:

`Host port : Container port`

So port 3000 on EC2 forwards requests to port 3000 inside the container.

## **Step 6. Test application**

Check container:

```
sudo docker ps
```

Test from EC2:

```
curl http://localhost:3000
```

Expected output:

```
Hello! Node.js Docker Server is Running.
```

You can also access it from your browser using:

```
http://YOUR_EC2_PUBLIC_IP:3000
```

For browser access, add an inbound Custom TCP rule for port 3000 in your EC2 Security Group, preferably restricted to your IP address.

Q3 completed

# **Q4. Push Docker image to Docker Hub**

**Aim:** Upload the Docker image created in Q3 to Docker Hub.

**What is Docker Hub?**

Docker Hub is an online repository where developers store and share Docker images.

[Container Registry 101: What You Need to Know | Wiz](https://images.openai.com/static-rsc-4/k5DhEkCrBlifkG9qAuxTSsZMttl0eCSqtOtSlwZmAfha3Lj_sPfqYcIvRD5Ib7lJiICNSSJLSxyBkngMwECVFsFy5gUnOJBjuaEFPM6ycgT_cgIpMv4buM3ew6PbPAuCuiFAu8l_tJxk6N0Aecc1x5763g0LxUF48B3te3naTa0?purpose=inline)

[wiz.io](https://www.wiz.io/academy/container-security/container-registries?utm_source=chatgpt.com)

## **Step 1. Create Docker Hub account**

Open:

[Docker Hub](https://hub.docker.com/?utm_source=chatgpt.com)

Sign up or log in.

Suppose your Docker Hub username is:

```
coderchitra
```

Use your actual Docker Hub username if different.

## **Step 2. Tag your Docker image**

```
sudo docker tag my-node-app:latest coderchitra/my-node-app:latest
```

Replace `coderchitra` with your Docker Hub username.

**Meaning:**

- `docker tag` – Assigns another name to an existing image.
- `coderchitra` – Docker Hub username.
- `my-node-app` – Repository name.
- `latest` – Image tag.

## **Step 3. Login to Docker Hub**

```
sudo docker login
```

Enter your Docker Hub username and password/token when prompted.

If using a Personal Access Token, paste the token as the password.

## **Step 4. Push image to Docker Hub**

```
sudo docker push coderchitra/my-node-app:latest
```

Replace the username with yours.

This uploads your image to Docker Hub.

## **Step 5. Verify**

Open Docker Hub:

[My Docker Hub repositories](https://hub.docker.com/repositories?utm_source=chatgpt.com)

You should see:

```
my-node-app
Tag: latest
```

Q4 completed

# **Assignment 6 – Quick revision**

| Practical                          | Commands / Concepts                                             |
| ---------------------------------- | --------------------------------------------------------------- |
| Q1. Image and container management | `pull`, `images`, `run`, `stop`, `start`, `ps`, `exec`, `prune` |
| Q2. PostgreSQL                     | `docker run`, `exec`, `psql`, `CREATE DATABASE`                 |
| Q3. Node.js Dockerfile             | `FROM`, `COPY`, `WORKDIR`, `EXPOSE`, `CMD`, `build`             |
| Q4. Docker Hub                     | `tag`, `login`, `push`                                          |

## **Important Docker commands to remember**

| Command          | Purpose                          |
| ---------------- | -------------------------------- |
| `docker pull`    | Download image                   |
| `docker images`  | List images                      |
| `docker rmi`     | Remove image                     |
| `docker run`     | Create and run container         |
| `docker ps`      | List running containers          |
| `docker ps -a`   | List all containers              |
| `docker stop`    | Stop container                   |
| `docker start`   | Start container                  |
| `docker restart` | Restart container                |
| `docker exec`    | Execute command inside container |
| `docker logs`    | View container logs              |
| `docker rm`      | Remove container                 |
| `docker build`   | Build image                      |
| `docker tag`     | Tag image                        |
| `docker login`   | Login to Docker Hub              |
| `docker push`    | Upload image                     |
| `docker pull`    | Download image                   |

## **Assignment completion tracker**

**Practical progress**

# **0/4**

Q1 – Docker images and containers (A–L)

Q2 – PostgreSQL container and database

Q3 – Node.js application and Dockerfile

Q4 – Push image to Docker Hub

**My recommendation:** Complete Q1 and Q2 first. Q3 and Q4 are particularly useful because you'll learn how to containerize your own application and publish it online.

One important AWS tip: Stop and remove test containers when finished, and avoid leaving unnecessary EC2 instances running. Keep your Docker Hub credentials private.

Let's complete this assignment practically, one question at a time!
