Let's finish with **Assignment 7: Advanced Docker (Docker Compose, Networking and Volumes)**.

I checked your college lab manual, pages 22–23. It contains **2 main practicals**:

1. Mongo-Express application using manual Docker commands.
2. Mongo-Express application using `docker-compose.yml`.&#x20;

   DevOps-LabBook 25-26(5).pdf

This assignment is actually easier once you understand how Docker containers communicate with each other.

# **First, understand the concept**

We're going to run two containers:

- **MongoDB:** Database where data is stored.
- **Mongo Express:** Web-based interface to manage MongoDB through a browser.

[Use Typescript + Docker to create a full-stake web application - HackMD](https://images.openai.com/static-rsc-4/eW57e_uIXjWPXQHYYaswrFl8NF2Y8fshDwVzXaBtTAd6f2Ht0uRW9M3FIh2m2o_M0gsHbfthZIKDjlB50uQLKbQ-D7vm1K5aj6-62Nl9Hyv-ikVrwr0C2ilKbvpGTB7uEyvdUZ48qQHI67qiQGhic6oWjWbCTG3MjsCfxojfK2M?purpose=inline)

[hackmd.io](https://hackmd.io/%40happyeric77/HJE2oRyV5?utm_source=chatgpt.com)

The communication flow:

```
Your Browser
     |
     | Port 8081
     v
Mongo Express Container
     |
     | Docker Network
     v
MongoDB Container
     |
     | Port 27017
     v
   Database
```

**Important:** Both containers must be connected to the same Docker network so they can communicate using container names.

# **Q1. Mongo-Express application using manual Docker commands**

**Aim:** Create MongoDB and Mongo Express containers manually using Docker commands.

Requirements:

- MongoDB container.
- Mongo Express container.
- Environment variables.
- Port mapping.
- Container names.
- Custom Docker network.

## **Step 1. Create a custom Docker network**

```
sudo docker network create mongo-network
```

**Meaning:** Creates a network named `mongo-network` so containers can communicate.

Check network:

```
sudo docker network ls
```

## **Step 2. Run MongoDB container**

Execute:

```
sudo docker run -d \
--name mongo \
--network mongo-network \
-p 27017:27017 \
-e MONGO_INITDB_ROOT_USERNAME=admin \
-e MONGO_INITDB_ROOT_PASSWORD=admin123 \
mongo:latest
```

**Understand the commands:**

| Command          | Meaning                    |
| ---------------- | -------------------------- |
| `docker run`     | Creates and runs container |
| `-d`             | Detached/background mode   |
| `--name mongo`   | Container name             |
| `--network`      | Connects to custom network |
| `-p 27017:27017` | Maps MongoDB port          |
| `-e`             | Sets environment variables |
| `mongo:latest`   | MongoDB image              |

Check container:

```
sudo docker ps
```

## **Step 3. Run Mongo Express container**

Now execute:

```
sudo docker run -d \
--name mongo-express \
--network mongo-network \
-p 8081:8081 \
-e ME_CONFIG_MONGODB_URL="mongodb://admin:admin123@mongo:27017/?authSource=admin" \
-e ME_CONFIG_BASICAUTH_ENABLED=false \
mongo-express:latest
```

**Understand the commands:**

| Command                       | Meaning                                              |
| ----------------------------- | ---------------------------------------------------- |
| `--name mongo-express`        | Container name                                       |
| `--network mongo-network`     | Same network as MongoDB                              |
| `-p 8081:8081`                | Maps Mongo Express port                              |
| `ME_CONFIG_MONGODB_URL`       | MongoDB connection URL                               |
| `ME_CONFIG_BASICAUTH_ENABLED` | Disables Mongo Express login protection for this lab |

Notice this part:

```
mongodb://admin:admin123@mongo:27017/
```

Here:

- `admin` = MongoDB username.
- `admin123` = MongoDB password.
- `mongo` = MongoDB container name.
- `27017` = MongoDB port.

Docker's internal DNS resolves `mongo` to the MongoDB container.

## **Step 4. Check both containers**

```
sudo docker ps
```

You should see:

```
CONTAINER ID   IMAGE             NAMES
xxxx           mongo:latest      mongo
xxxx           mongo-express     mongo-express
```

## **Step 5. Access Mongo Express in browser**

Open:

```
http://YOUR_EC2_PUBLIC_IP:8081
```

[How to set up Mongo Express? Comprehensive Guide](https://images.openai.com/static-rsc-4/JJN4yL2yyudo5mgu0unw_0J3MPDLTro1RkSUO7HcipF3RoOMl8YrMxldZEw-cNFHNc_-0OiMLy7wpfksY5RK85-qKrYYR57QALPUusnkJ0gKIkypUm2HuF8VXjg-2XMHckPlSISU4GYXqYtgdmaNrzGDdmZj71FhHHfUfh1qQIw?purpose=inline)

[hevodata.com](https://hevodata.com/learn/mongo-express/?utm_source=chatgpt.com)

You should see the Mongo Express dashboard.

If using AWS EC2, add an inbound security group rule:

| Type       | Port | Source            |
| ---------- | ---- | ----------------- |
| Custom TCP | 8081 | Your public IP/32 |

Don't expose MongoDB port 27017 publicly. Also, don't use the lab's disabled authentication setting for a publicly accessible production deployment.

Q1 completed

# **Q2. Mongo-Express application using Docker Compose**

**Aim:** Run MongoDB and Mongo Express using a single `docker-compose.yml` file.

In Q1, we manually executed separate Docker commands.

In Q2, we'll put all configurations in one YAML file and start both containers together.

**What is Docker Compose?**

Docker Compose is a tool used to define and manage multiple Docker containers using a single YAML configuration file.

[Streamlining Multi-Container Deployment with Docker Compose | by Joshua Adeyemi | Medium](https://images.openai.com/static-rsc-4/UvseIjjDj1daItPRl4hueMOW5b7LTfgXWhtCkwhh5M-1ySlX2Zz2qPN-fkeA_DWDg-2IFCAMjIDT53VZD9WsyC1wbm9COQNPnJqxzaKKnGgjSB6vtx4tf9zaWwAdL76VeeILHL4LxUYk8TQCRr_PBeMR3gCjqO2JVLc-XXGudbU?purpose=inline)

[medium.com](https://medium.com/%40adeyemijoshua/streamlining-multi-container-deployment-with-docker-compose-531f7b7ccd08?utm_source=chatgpt.com)

## **Step 1. Create project directory**

```
mkdir mongo-compose
cd mongo-compose
```

## **Step 2. Create docker-compose.yml**

```
nano docker-compose.yml
```

Write this code:

```

services:

  mongo:
    image: mongo:latest
    container_name: mongo
    restart: always

    environment:
      MONGO_INITDB_ROOT_USERNAME: admin
      MONGO_INITDB_ROOT_PASSWORD: admin123

    ports:
      - "27017:27017"

  mongo-express:
    image: mongo-express:latest
    container_name: mongo-express
    restart: always

    ports:
      - "8081:8081"

    environment:
      ME_CONFIG_MONGODB_URL: mongodb://admin:admin123@mongo:27017/?authSource=admin
      ME_CONFIG_BASICAUTH_ENABLED: "false"

    depends_on:
      - mongo

```

## **Step 3. Understand the YAML file**

| Instruction       | Meaning                             |
| ----------------- | ----------------------------------- |
| `services`        | Defines containers                  |
| `mongo`           | MongoDB service                     |
| `image`           | Docker image to use                 |
| `container_name`  | Assigns container name              |
| `restart: always` | Automatically restarts container    |
| `environment`     | Sets environment variables          |
| `ports`           | Maps host and container ports       |
| `depends_on`      | Starts MongoDB before Mongo Express |

**Important difference from Q1:**

In Docker Compose, both services automatically join the same default network.

Therefore, we don't need to manually create a Docker network.

Mongo Express can communicate with MongoDB using:

```
mongo:27017
```

Here `mongo` is the service name.

## **Step 4. Start both containers**

First check Docker Compose:

```
sudo docker compose version
```

Now execute:

```
sudo docker compose up -d
```

This command:

1. Reads `docker-compose.yml`.
2. Downloads required images if missing.
3. Creates containers.
4. Creates a default network.
5. Starts both containers.

## **Step 5. Check running containers**

```
sudo docker compose ps
```

You should see:

```
NAME            STATUS
mongo           Up
mongo-express   Up
```

## **Step 6. Access Mongo Express**

Open your browser:

```
http://YOUR_EC2_PUBLIC_IP:8081
```

You should see the Mongo Express dashboard.

Q2 completed

## **Step 7. Useful Docker Compose commands**

These commands are important for your practical and viva.

| Command                  | Purpose                                        |
| ------------------------ | ---------------------------------------------- |
| `docker compose up -d`   | Start all services                             |
| `docker compose down`    | Stop and remove containers and default network |
| `docker compose ps`      | Display containers                             |
| `docker compose logs`    | Display logs                                   |
| `docker compose stop`    | Stop services                                  |
| `docker compose start`   | Start stopped services                         |
| `docker compose restart` | Restart services                               |
| `docker compose pull`    | Download latest configured images              |

To stop and remove the containers after the practical:

```
sudo docker compose down
```

# **Assignment 7 – Quick revision**

## **Q1 vs Q2**

| Feature             | Q1: Manual Docker | Q2: Docker Compose     |
| ------------------- | ----------------- | ---------------------- |
| Container creation  | `docker run`      | YAML file              |
| Network             | Manually created  | Automatically created  |
| Configuration       | Multiple commands | Single YAML file       |
| Starting containers | Separate commands | `docker compose up -d` |
| Managing containers | Docker commands   | Compose commands       |

## **Important concepts**

| Concept               | Meaning                                |
| --------------------- | -------------------------------------- |
| Docker Network        | Allows containers to communicate       |
| MongoDB               | NoSQL database                         |
| Mongo Express         | Web-based MongoDB management interface |
| Docker Compose        | Manages multiple containers            |
| YAML                  | Configuration file format              |
| Environment Variables | Pass configuration to containers       |
| Port Mapping          | Connects host port to container port   |
| `depends_on`          | Defines service startup dependency     |
| Volumes               | Persist container data                 |

## **Assignment 7 – Completion tracker**

**Practical progress**

# **0/7**

Q1 – Create custom Docker network

Q1 – Run MongoDB container

Q1 – Run Mongo Express container

Q1 – Access dashboard through browser

Q2 – Create docker-compose.yml

Q2 – Start services using docker compose up -d

Q2 – Verify containers and dashboard

**A final practical tip:** MongoDB containers created without a volume can lose their database data when removed. For this assignment, the basic setup is enough, but in real projects we use Docker volumes to persist database data.

Congratulations! You've reached the final practical of your DevOps lab assignments.

My recommendation: Practise Q1 manually first, then Q2 using Compose. Once both work, you should be comfortable explaining Docker networking, container communication, environment variables and Compose in your viva.
