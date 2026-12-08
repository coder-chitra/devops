Let's move to **Assignment 4: Provisioning and Project Setup using Terraform**.

I checked your college lab manual (pages 12–14). It contains **5 practicals**, mainly focused on AWS EC2 and Terraform.&#x20;

DevOps-LabBook 25-26(5).pdf

This assignment is important because it introduces **Infrastructure as Code (IaC)** – one of the core concepts in DevOps.

We'll use:

- AWS EC2 – To create and host our server.
- Ubuntu – Operating system.
- Apache2 – Web server.
- Terraform – To automate AWS infrastructure creation.
- AWS Security Groups – To control network access.

# **First, understand Terraform**

Normally, if you want to create an EC2 instance, you go to AWS Console and manually configure everything.

With Terraform, you write configuration code, and Terraform creates the infrastructure automatically.

[Terraform Workflow Process Explained | Build5Nines](https://images.openai.com/static-rsc-4/-hIjd4NPu1BOmT9yCYEqMD7dSczAH0ekS8ufhNZETtTrO0aJpZ6fpfmgHQGxQXeNnufildwiD1cDUVrFCo0siQ7vyHX5spwwO2n8chhTlKXeRNpexzn0bGRIhxK0R9_ZeFgYKMTq6MnBMdFFEcw4kE6Bgq6VARwCh6aWYIIYh84?purpose=inline)

[build5nines.com](https://build5nines.com/terraform-workflow-process-explained/?utm_source=chatgpt.com)

Remember these four commands:

| Command              | Purpose                    |
| -------------------- | -------------------------- |
| `terraform init`     | Initializes Terraform      |
| `terraform validate` | Checks configuration       |
| `terraform plan`     | Shows what will be created |
| `terraform apply`    | Creates infrastructure     |

# **Assignment 4 – Q1. Manual configuration of Ubuntu EC2**

**Aim:** Set up a sample project on an Ubuntu EC2 instance manually.

The assignment asks us to:

1. Install Apache2.
2. Download sample project files.
3. Transfer files and directories to the appropriate location.
4. Access the project using the private IP address.

## **Step 1. Connect to your EC2 instance**

From your local CMD:

```
ssh -i "mykey.pem" ubuntu@YOUR_EC2_PUBLIC_IP
```

## **Step 2. Update packages**

```
sudo apt update
```

## **Step 3. Install Apache2**

```
sudo apt install apache2 -y
```

Start Apache:

```
sudo systemctl start apache2
```

Enable Apache on system startup:

```
sudo systemctl enable apache2
```

Check status:

```
sudo systemctl status apache2
```

You should see:

```
Active: active (running)
```

## **Step 4. Create sample project**

Let's create a simple HTML website.

```
mkdir myproject
cd myproject
nano index.html
```

Add:

```

<!DOCTYPE html>
<html>
<head>
    <title>My DevOps Project</title>
</head>
<body>
    <h1>Welcome to My Website</h1>
    <p>This website is hosted on AWS EC2 using Apache.</p>
</body>
</html>

```

Save and exit.

## **Step 5. Deploy project files to Apache**

Apache serves website files from:

```
/var/www/html/
```

Copy your project files:

```
sudo cp -r * /var/www/html/
```

## **Step 6. Allow HTTP traffic**

Go to:

AWS Console → EC2 → Instances → Your Instance → Security → Security Groups → Edit inbound rules.

Add:

| Type | Port | Source    |
| ---- | ---- | --------- |
| HTTP | 80   | 0.0.0.0/0 |

## **Step 7. Access website**

Find your EC2 private IP in the AWS Console.

From a browser on a machine that can access the EC2 private network, visit:

```
http://YOUR_EC2_PRIVATE_IP
```

For access from your ordinary home internet, use the public IP instead:

```
http://YOUR_EC2_PUBLIC_IP
```

Q1 completed

# **Q2. Create an AWS EC2 instance using Terraform**

**Aim:** Write a Terraform configuration file to create an EC2 instance with these specifications from your lab manual.

| Specification | Value                                    |
| ------------- | ---------------------------------------- |
| Region        | ap-south-1                               |
| AMI ID        | ami-00bb6a80f (as printed in lab manual) |
| Instance type | t2.micro                                 |
| Name tag      | ExampleAppServerInstance                 |

**Important:** The AMI ID printed in your manual appears incomplete. AWS AMI IDs are longer. Before running Terraform, obtain a valid Ubuntu AMI ID for `ap-south-1` from the EC2 AMI catalog. Don't use the incomplete ID as-is.

## **Step 1. Install Terraform on EC2**

Check:

```
terraform --version
```

If it is not installed, install it using HashiCorp's official Ubuntu installation instructions:

[Install Terraform – Official Documentation](https://developer.hashicorp.com/terraform/install?utm_source=chatgpt.com)

## **Step 2. Create project directory**

```
mkdir terraform-assignment
cd terraform-assignment
```

Create configuration:

```
nano main.tf
```

## **Step 3. Write Terraform code**

```

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "aws_instance" "example" {
  ami           = "REPLACE_WITH_VALID_UBUNTU_AMI"
  instance_type = "t2.micro"

  tags = {
    Name = "ExampleAppServerInstance"
  }
}

```

Replace the AMI placeholder with a valid AMI ID.

## **Step 4. Configure AWS credentials**

Terraform needs permission to create AWS resources.

If you're working on your EC2 instance, you can configure an IAM role with suitable EC2 permissions and let Terraform use it.

Alternatively, on your local machine, configure AWS CLI credentials:

```
aws configure
```

Don't hardcode AWS access keys in your Terraform files.

## **Step 5. Run Terraform commands**

Execute these one by one:

**1. Initialize**

```
terraform init
```

Downloads the AWS provider.

**2. Validate**

```
terraform validate
```

Checks whether the configuration is valid.

**3. Plan**

```
terraform plan
```

Shows the infrastructure Terraform intends to create.

**4. Apply**

```
terraform apply
```

Type:

```
yes
```

Terraform will create your EC2 instance.

## **Step 6. Verify**

Go to AWS Console → EC2 → Instances.

You should see:

```
Name: ExampleAppServerInstance
Type: t2.micro
Region: ap-south-1
```

Q2 completed

# **Q3. Use variables.tf to dynamically assign EC2 Name tag**

**Aim:** Instead of hardcoding the EC2 instance name in `main.tf`, use a variable defined in `variables.tf`.

**What is a variable in Terraform?**

A variable stores a value that can be reused in Terraform configuration.

For example:

Instead of writing:

```
Name = "MyServer"
```

We write:

```
Name = var.instance_name
```

## **Step 1. Create variables.tf**

Inside your Terraform project:

```
nano variables.tf
```

Write:

```

variable "instance_name" {
  description = "Name of EC2 instance"
  type        = string
  default     = "ExampleAppServerInstance"
}

```

## **Step 2. Update main.tf**

Find the existing `tags` section and replace it with:

```
tags = {
  Name = var.instance_name
}
```

Your EC2 resource will look like:

```

resource "aws_instance" "example" {
  ami           = "YOUR_VALID_AMI_ID"
  instance_type = "t2.micro"

  tags = {
    Name = var.instance_name
  }
}

```

## **Step 3. Execute**

```
terraform validate
terraform plan
```

If you want to change the instance name:

```
terraform apply -var="instance_name=MyNewServer"
```

**Important concepts:**

| Term                | Meaning                 |
| ------------------- | ----------------------- |
| `variable`          | Defines a variable      |
| `default`           | Default value           |
| `type`              | Data type               |
| `var.instance_name` | Accesses variable value |

Q3 completed

# **Q4. Display EC2 details using outputs.tf**

**Aim:** Display the following after Terraform creates an EC2 instance:

1. EC2 Instance ID.
2. EC2 Public IP address.

**What is output in Terraform?**

Output displays useful information about the infrastructure created by Terraform.

## **Step 1. Create outputs.tf**

```
nano outputs.tf
```

Write:

```

output "instance_id" {
  description = "ID of EC2 instance"
  value       = aws_instance.example.id
}

output "public_ip" {
  description = "Public IP of EC2 instance"
  value       = aws_instance.example.public_ip
}

```

Here, `aws_instance.example` refers to the EC2 resource defined in `main.tf`.

## **Step 2. Execute Terraform**

```
terraform validate
terraform plan
terraform apply
```

If the instance already exists and only outputs were added, Terraform can refresh its state and display the outputs without creating another instance.

## **Step 3. View outputs**

```
terraform output
```

Example:

```
instance_id = "i-0123456789abcdef0"

public_ip = "13.201.191.106"
```

**Important concepts:**

| Term                      | Meaning                 |
| ------------------------- | ----------------------- |
| `output`                  | Defines output value    |
| `instance_id`             | Output name             |
| `aws_instance.example.id` | Retrieves EC2 ID        |
| `public_ip`               | Retrieves EC2 public IP |
| `terraform output`        | Displays outputs        |

Q4 completed

# **Q5. Deploy Mini Finance website using Terraform and EC2**

Most important practical

**Aim:** Deploy a web application on AWS EC2 using Terraform.

Your lab manual requires:

| Component      | Requirement               |
| -------------- | ------------------------- |
| AMI            | Ubuntu                    |
| Instance type  | t2.micro                  |
| Key pair       | mykey                     |
| Storage        | 10 GiB SSD                |
| Security group | SSH and HTTP              |
| Software       | Apache2, wget, unzip, vim |
| Website        | Mini Finance template     |

We'll automate the entire setup using Terraform and a `user_data` script.

**What is user_data?**

User Data is a script that AWS executes when an EC2 instance first launches. We can use it to install software and deploy our website automatically.

## **Step 1. Create project directory**

```
mkdir mini-finance
cd mini-finance
```

We'll create three files:

```
mini-finance/
│
├── main.tf
├── variables.tf
└── outputs.tf
```

## **Step 2. Create variables.tf**

```
nano variables.tf
```

Write:

```

variable "instance_name" {
  default = "MiniFinanceServer"
}

variable "my_ip" {
  description = "Your public IP address with /32"
  type        = string
}

```

For `my_ip`, enter your public IP followed by `/32`, for example `203.0.113.10/32` (replace with your actual IP).

## **Step 3. Create main.tf**

```
nano main.tf
```

Write:

```

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

# Security Group
resource "aws_security_group" "web_sg" {
  name = "mini-finance-sg"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instance
resource "aws_instance" "web" {
  ami           = "YOUR_VALID_UBUNTU_AMI_ID"
  instance_type = "t2.micro"

  key_name = "mykey"

  vpc_security_group_ids = [
    aws_security_group.web_sg.id
  ]

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
  }

  user_data = <<-EOF
    #!/bin/bash

    apt-get update -y

    apt-get install -y apache2 wget unzip vim

    cd /tmp

    wget https://www.tooplate.com/zip-templates/2135_mini_finance.zip

    mkdir -p /tmp/mini_finance

    unzip -o 2135_mini_finance.zip -d /tmp/mini_finance

    SITE_DIR=$(dirname "$(find /tmp/mini_finance -name index.html -print -quit)")

    cp -r "$SITE_DIR"/. /var/www/html/

    systemctl enable apache2
    systemctl restart apache2
  EOF

  tags = {
    Name = var.instance_name
  }
}

```

Replace `YOUR_VALID_UBUNTU_AMI_ID` with a valid Ubuntu AMI ID from the Mumbai region.

## **Step 4. Create outputs.tf**

```
nano outputs.tf
```

Write:

```

output "instance_id" {
  value = aws_instance.web.id
}

output "public_ip" {
  value = aws_instance.web.public_ip
}

output "website_url" {
  value = "http://${aws_instance.web.public_ip}"
}

```

## **Step 5. Execute Terraform commands**

Run these commands one by one.

**1. Initialize Terraform**

```
terraform init
```

**2. Validate configuration**

```
terraform validate
```

**3. Plan infrastructure**

```
terraform plan -var="my_ip=YOUR_PUBLIC_IP/32"
```

**4. Apply configuration**

```
terraform apply -var="my_ip=YOUR_PUBLIC_IP/32"
```

Type `yes`.

## **Step 6. Verify EC2 instance**

Open:

AWS Console → EC2 → Instances.

Check:

- Instance state: Running
- Instance type: t2.micro
- Name: MiniFinanceServer
- Security group: mini-finance-sg

## **Step 7. Open your website**

Run:

```
terraform output website_url
```

Copy the URL and open it in your browser.

[50 Free Bootstrap 5 Templates with Source Code - Dashboards, Admin Templates & More](https://images.openai.com/static-rsc-4/KpGBrIvtFLyedz6gTHGmRFxtYYI9D4oDo5_IF5Rw7uX523NXF7BM0tcRNuYuGF3lMNSxK9LdPLCKt3iSaoU9BeAxSIQwWSEsZM35J0yPigSY-U57n3erX3-vDxibDoC8AQPTgy-fQGl036GF_lJn9uAhCsZL7CyEOUULGu-8kfE?purpose=inline)

[codewithfaraz.com](https://www.codewithfaraz.com/article/195/50-free-bootstrap-5-templates-with-source-code-dashboards-admin-templates-more?utm_source=chatgpt.com)

Your Mini Finance website should be accessible!

**Important:** User Data runs during the initial instance launch. Website deployment can take a few minutes. If the page doesn't load immediately, check the instance's `/var/log/cloud-init-output.log` file through SSH.

Q5 completed

# **Assignment 4 – Quick revision**

| Q.  | Practical                    | Main concept                |
| --- | ---------------------------- | --------------------------- |
| 1   | Manual EC2 website setup     | Apache2                     |
| 2   | Create EC2 using Terraform   | `main.tf`                   |
| 3   | Dynamic instance name        | `variables.tf`              |
| 4   | Display EC2 information      | `outputs.tf`                |
| 5   | Automated website deployment | Security Groups + User Data |

## **Important Terraform commands**

| Command              | Purpose                            |
| -------------------- | ---------------------------------- |
| `terraform init`     | Initialize project                 |
| `terraform validate` | Validate configuration             |
| `terraform plan`     | Preview changes                    |
| `terraform apply`    | Create resources                   |
| `terraform output`   | Display outputs                    |
| `terraform show`     | Show current state                 |
| `terraform destroy`  | Delete Terraform-managed resources |
| `terraform fmt`      | Format Terraform files             |

## **Assignment completion tracker**

**Your practical progress**

# **0/5**

Q1 – Manual Apache EC2 setup

Q2 – Create EC2 using Terraform

Q3 – Use variables.tf

Q4 – Display outputs using outputs.tf

Q5 – Mini Finance deployment using User Data

**One important AWS cost reminder:** EC2 instances and EBS volumes can incur charges. After completing and verifying each Terraform practical, use `terraform destroy` if you no longer need its resources. Don't destroy an instance you still need for another assignment.

**My recommendation:** Complete Q1 first, then Q2–Q4 together because they build on the same Terraform project. Finally, do Q5 as a separate project.

Let's start with Q1 on your existing Ubuntu EC2 instance!
