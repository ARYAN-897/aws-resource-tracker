# AWS Resource Tracker using AWS CLI and Bash Scripting

**Version:** v1.0  
**Author:** Aryan Mathur  
**Date:** 26 December 2026  
**Project Type:** AWS Cloud / DevOps / Infrastructure Automation  

A basic AWS resource inventory and reporting automation lab that demonstrates how to use AWS CLI commands inside an Ubuntu Amazon EC2 instance to retrieve resource details across multiple AWS services. A Bash script (`aws_resource_tracker.sh`) automates listing resources from Amazon S3, Amazon EC2, AWS Lambda, and AWS IAM using temporary credentials provided by an attached IAM Role (`EC2-SSM-Role`)—without storing long-term access keys on the instance.

> **Scope Note:** This project is a foundational cloud automation and inventory-reporting lab. It is **not** a production-grade monitoring system and does not detect cost anomalies, resource utilization, performance bottlenecks, or security threats.

---

## Table of Contents

- [Project Objectives](#project-objectives)
- [Technology Stack & Lab Environment](#technology-stack--lab-environment)
- [Architecture](#architecture)
- [Repository Structure](#repository-structure)
- [Prerequisites](#prerequisites)
- [IAM Configuration & Authentication](#iam-configuration--authentication)
- [Implementation Steps](#implementation-steps)
- [Bash Script Breakdown](#bash-script-breakdown)
- [Sample Output](#sample-output)
- [Troubleshooting](#troubleshooting)
- [Screenshots](#screenshots)
- [Security Best Practices](#security-best-practices)
- [Learning Outcomes](#learning-outcomes)
- [Future Improvements](#future-improvements)
- [Author](#author)

---

## Project Objectives

- Automate basic AWS resource inventory reporting across S3, EC2, Lambda, and IAM using Bash and AWS CLI v2.
- Authenticate AWS CLI commands securely from an EC2 instance using an IAM Role and Instance Profile instead of hardcoded credentials or local CLI profiles.
- Apply the principle of least privilege by scoping IAM permissions strictly to the required read/list API actions.
- Practice Linux server administration, SSH connectivity, Vim editing, and real-world AWS CLI troubleshooting.

---

## Technology Stack & Lab Environment

| Component | Specification |
| :--- | :--- |
| **Cloud Provider** | Amazon Web Services (AWS) |
| **Compute Service** | Amazon EC2 (`t3.micro`) |
| **Operating System** | Ubuntu Linux |
| **AWS Region** | `us-east-1` |
| **SSH Clients** | MobaXterm and Windows PowerShell |
| **AWS CLI Version** | `2.31.35` |
| **Scripting Language** | Bash |
| **Authentication Method** | IAM Instance Profile / IAM Role |
| **IAM Role Name** | `EC2-SSM-Role` |
| **Script Name** | `aws_resource_tracker.sh` |
| **AWS Account ID** | `<AWS_ACCOUNT_ID>` (redacted for security) |

---

## Architecture

```mermaid
flowchart LR
    subgraph Local["Windows Workstation"]
        Client["MobaXterm / PowerShell\n(SSH Client)"]
    end

    subgraph AWS["AWS Cloud (us-east-1)"]
        subgraph EC2Host["Amazon EC2 (Ubuntu Linux - t3.micro)"]
            Script["aws_resource_tracker.sh\n(Bash Script)"]
            CLI["AWS CLI v2.31.35"]
            Profile["EC2 Instance Profile"]
        end

        Role["IAM Role: EC2-SSM-Role\n(Temporary STS Credentials)"]

        subgraph Services["Queried AWS Services"]
            S3["Amazon S3\n(s3:ListAllMyBuckets)"]
            EC2["Amazon EC2\n(ec2:DescribeInstances)"]
            Lambda["AWS Lambda\n(lambda:ListFunctions)"]
            IAM["AWS IAM\n(iam:ListUsers)"]
        end
    end

    Client -- "SSH (ubuntu@<EC2_PUBLIC_IP>)" --> EC2Host
    Script -- "Executes Commands" --> CLI
    Profile -- "Assumes Role" --> Role
    Role -- "Provides Temporary Credentials" --> CLI
    CLI -- "API Queries" --> S3
    CLI -- "API Queries" --> EC2
    CLI -- "API Queries" --> Lambda
    CLI -- "API Queries" --> IAM
    Services -- "Formatted Resource Output" --> Client
```

### Script Execution & Data Flow Diagram

![AWS Resource Tracker Data Flow Diagram](screenshots/architecture-diagram.jpg)

<details>
<summary>View Mermaid Source (generated via GitDiagram)</summary>

```mermaid
flowchart TD

subgraph group_inventory_reporting["Inventory reporting"]
  node_inventory_script["Inventory script"]
  node_s3_bucket_listing["S3 bucket listing"]
  node_ec2_instance_listing["EC2 instance listing"]
  node_lambda_function_listing["Lambda function listing"]
  node_iam_user_listing["IAM user listing"]
  node_printed_inventory_report["Printed inventory report"]
end

node_operator(("Operator"))
node_aws_cli{{"AWS CLI"}}
node_ec2_instance_role_credentials{{"EC2 instance role credentials"}}
node_amazon_s3{{"Amazon S3"}}
node_amazon_ec2{{"Amazon EC2"}}
node_aws_lambda{{"AWS Lambda"}}
node_aws_iam{{"AWS IAM"}}

node_operator -->|"runs"| node_inventory_script
node_inventory_script -->|"lists buckets"| node_s3_bucket_listing
node_inventory_script -->|"lists instances"| node_ec2_instance_listing
node_inventory_script -->|"lists functions"| node_lambda_function_listing
node_inventory_script -->|"lists users"| node_iam_user_listing
node_inventory_script -->|"prints results"| node_printed_inventory_report
node_s3_bucket_listing -->|"requests listing"| node_aws_cli
node_s3_bucket_listing -->|"returns buckets"| node_amazon_s3
node_ec2_instance_listing -->|"requests listing"| node_aws_cli
node_ec2_instance_listing -->|"returns instances"| node_amazon_ec2
node_lambda_function_listing -->|"requests listing"| node_aws_cli
node_lambda_function_listing -->|"returns functions"| node_aws_lambda
node_iam_user_listing -->|"requests listing"| node_aws_cli
node_iam_user_listing -->|"returns users"| node_aws_iam
node_aws_cli -->|"obtains temporary credentials"| node_ec2_instance_role_credentials
node_aws_cli -->|"queries buckets"| node_amazon_s3
node_aws_cli -->|"queries instances"| node_amazon_ec2
node_aws_cli -->|"queries functions"| node_aws_lambda
node_aws_cli -->|"queries users"| node_aws_iam
node_s3_bucket_listing -->|"supplies bucket results"| node_printed_inventory_report
node_ec2_instance_listing -->|"supplies instance results"| node_printed_inventory_report
node_lambda_function_listing -->|"supplies function results"| node_printed_inventory_report
node_iam_user_listing -->|"supplies user results"| node_printed_inventory_report

click node_inventory_script "https://github.com/aryan-897/aws-resource-tracker/blob/main/aws_resource_tracker.sh"
click node_s3_bucket_listing "https://github.com/aryan-897/aws-resource-tracker/blob/main/aws_resource_tracker.sh"
click node_ec2_instance_listing "https://github.com/aryan-897/aws-resource-tracker/blob/main/aws_resource_tracker.sh"
click node_lambda_function_listing "https://github.com/aryan-897/aws-resource-tracker/blob/main/aws_resource_tracker.sh"
click node_iam_user_listing "https://github.com/aryan-897/aws-resource-tracker/blob/main/aws_resource_tracker.sh"
click node_printed_inventory_report "https://github.com/aryan-897/aws-resource-tracker/blob/main/aws_resource_tracker.sh"

classDef toneNeutral fill:#f8fafc,stroke:#334155,stroke-width:1.5px,color:#0f172a
classDef toneBlue fill:#dbeafe,stroke:#2563eb,stroke-width:1.5px,color:#172554
classDef toneAmber fill:#fef3c7,stroke:#d97706,stroke-width:1.5px,color:#78350f
classDef toneMint fill:#dcfce7,stroke:#16a34a,stroke-width:1.5px,color:#14532d
classDef toneRose fill:#ffe4e6,stroke:#e11d48,stroke-width:1.5px,color:#881337
classDef toneIndigo fill:#e0e7ff,stroke:#4f46e5,stroke-width:1.5px,color:#312e81
classDef toneTeal fill:#ccfbf1,stroke:#0f766e,stroke-width:1.5px,color:#134e4a
class node_inventory_script,node_s3_bucket_listing,node_ec2_instance_listing,node_lambda_function_listing,node_iam_user_listing,node_printed_inventory_report toneBlue
class node_operator,node_aws_cli,node_ec2_instance_role_credentials,node_amazon_s3,node_amazon_ec2,node_aws_lambda,node_aws_iam toneIndigo
```

</details>

---

## Repository Structure

```text
aws-resource-tracker/
│
├── README.md
├── aws_resource_tracker.sh
├── iam-policy.json
│
├── screenshots/
│   ├── bash-script-contents.png
│   ├── iam-role.png
│   ├── script-execution.png
│   ├── aws-cli-not-found.png
│   └── iam-access-denied.png
│
└── .gitignore
```

---

## Prerequisites

- An active AWS account (`<AWS_ACCOUNT_ID>`).
- An SSH key pair (`.pem` / `.ppk`) for connecting to the EC2 instance.
- MobaXterm or Windows PowerShell installed on the local Windows machine.
- Basic familiarity with Linux terminal commands and the AWS Management Console.

---

## IAM Configuration & Authentication

### How EC2 IAM Role Authentication Works

1. **EC2 IAM Role:** An IAM role (`EC2-SSM-Role`) is an AWS identity with specific permission policies attached to it. Unlike an IAM user, it does not have permanent passwords or long-term access keys.
2. **Instance Profile:** An instance profile is the container that passes the IAM role to an EC2 instance at launch or while running.
3. **Temporary Credentials:** When the AWS CLI runs inside the EC2 instance without explicit credentials, it queries the EC2 Instance Metadata Service (IMDS). AWS Security Token Service (STS) automatically provides short-lived, auto-rotating temporary credentials for `EC2-SSM-Role`.
4. **Why Long-Term Access Keys Are Not Required:** Because the EC2 instance inherits temporary credentials via its instance profile, there is no need to run `aws configure` or store `~/.aws/credentials` on the server—eliminating the risk of leaked static keys.

### Why `--profile learning` Was Removed

During initial testing, commands included `--profile learning`, which referenced a named profile configured on the local Windows workstation. Inside the Ubuntu EC2 instance, that local profile does not exist. Removing `--profile learning` allows the AWS CLI to fall back to the default credential provider chain and automatically use the attached `EC2-SSM-Role` instance profile.

| Aspect | Local AWS CLI Profile (`--profile learning`) | EC2 IAM Role (`EC2-SSM-Role`) |
| :--- | :--- | :--- |
| **Credential Type** | Long-term IAM user access key & secret key | Short-term temporary STS credentials |
| **Storage Location** | `~/.aws/credentials` on local machine | Provided dynamically via EC2 Instance Metadata |
| **Rotation** | Manual rotation required | Automatically rotated by AWS |
| **Best Use Case** | Local developer workstations | Workloads running inside Amazon EC2 |

### Least-Privilege IAM Policy (`iam-policy.json`)

Instead of attaching `AdministratorAccess`, a custom inline policy (`AWSResourceTrackerReadOnly`) was created and attached to `EC2-SSM-Role` with only the four required list/describe actions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:ListAllMyBuckets"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "ec2:DescribeInstances"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "lambda:ListFunctions"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "iam:ListUsers"
      ],
      "Resource": "*"
    }
  ]
}
```

| Action | Purpose |
| :--- | :--- |
| `s3:ListAllMyBuckets` | Required by `aws s3 ls` to list all S3 buckets in the AWS account. |
| `ec2:DescribeInstances` | Required by `aws ec2 describe-instances` to retrieve EC2 instance metadata. |
| `lambda:ListFunctions` | Required by `aws lambda list-functions` to list Lambda functions in the region. |
| `iam:ListUsers` | Required by `aws iam list-users` to list IAM users in the account. |

---

## Implementation Steps

### Step 1: Launch an Ubuntu EC2 Instance
1. Open the **AWS Management Console** and navigate to **EC2** in the `us-east-1` region.
2. Launch an **Ubuntu Linux** instance using the **`t3.micro`** instance type.
3. Select or create an SSH key pair and configure the security group to allow inbound **SSH (port 22)** from your IP address.

### Step 2: Connect Using MobaXterm and SSH
Connect to the running instance using MobaXterm (or Windows PowerShell) with the `ubuntu` user and your private key:

```bash
ssh -i /path/to/your-key.pem ubuntu@<EC2_PUBLIC_IP>
```

### Step 3: Install AWS CLI on Ubuntu
Update the package index and install the AWS CLI:

```bash
sudo apt update
sudo apt install awscli -y
```

### Step 4: Verify AWS CLI Installation
Confirm the installed AWS CLI version (`2.31.35` in this lab):

```bash
aws --version
```

### Step 5: Attach the `EC2-SSM-Role` Instance Profile
1. In the **EC2 Console**, select the running instance.
2. Choose **Actions** → **Security** → **Modify IAM role**.
3. Select **`EC2-SSM-Role`** (with the least-privilege `AWSResourceTrackerReadOnly` policy attached) and save.

### Step 6: Verify AWS Identity
Verify that the EC2 instance is authenticating via the attached IAM role rather than static credentials:

```bash
aws sts get-caller-identity
```

### Step 7: Create the Bash Script
Create and edit the script using Vim:

```bash
vim aws_resource_tracker.sh
```

Paste the final script contents, then save and exit (`:wq`).

### Step 8: Make the Script Executable
Grant execute permissions to the script:

```bash
chmod +x aws_resource_tracker.sh
```

### Step 9: Execute the Script
Run the script to generate the AWS resource report:

```bash
./aws_resource_tracker.sh
```

---

## Bash Script Breakdown

### Complete Script (`aws_resource_tracker.sh`)

```bash
#!/bin/bash

#######################################################
# Author: Aryan
# Date: 26th-Dec
# Version: v1
#
# This script will report AWS resource usage
#######################################################

echo "========== S3 BUCKETS =========="
aws s3 ls

echo "========== EC2 INSTANCES =========="
aws ec2 describe-instances --region us-east-1 \
--query "Reservations[*].Instances[*].[InstanceId,State.Name,InstanceType]" \
--output table

echo "========== LAMBDA FUNCTIONS =========="
aws lambda list-functions --region us-east-1 \
--query "Functions[*].[FunctionName,Runtime]" \
--output table

echo "========== IAM USERS =========="
aws iam list-users \
--query "Users[*].[UserName,CreateDate]" \
--output table
```

### Command-by-Command Explanation

1. **`#!/bin/bash`**: Shebang line telling the OS to execute the script using the Bash shell.
2. **`aws s3 ls`**: Lists all Amazon S3 buckets owned by the AWS account along with their creation timestamps.
3. **`aws ec2 describe-instances --region us-east-1 --query "Reservations[*].Instances[*].[InstanceId,State.Name,InstanceType]" --output table`**: Queries EC2 instances in `us-east-1`, uses JMESPath `--query` to extract only the Instance ID, current state, and instance type, and formats the result as a readable ASCII table.
4. **`aws lambda list-functions --region us-east-1 --query "Functions[*].[FunctionName,Runtime]" --output table`**: Lists AWS Lambda functions in `us-east-1` and displays each function's name and runtime in a table.
5. **`aws iam list-users --query "Users[*].[UserName,CreateDate]" --output table`**: Lists IAM users in the account (IAM is a global service, so no `--region` flag is needed) and displays each user's name and creation date in a table.

---

## Sample Output

> **Note:** The output below is **illustrative** of a complete successful run. In the captured lab execution screenshot ([`screenshots/script-execution.png`](screenshots/script-execution.png)), S3 buckets, EC2 instances, and IAM users succeeded while Lambda returned `AccessDeniedException` prior to adding `lambda:ListFunctions`.

```text
========== S3 BUCKETS ==========
2026-11-29 14:50:16 example-bucket-name

========== EC2 INSTANCES ==========
-------------------------------------------------
|               DescribeInstances               |
+---------------------+----------+--------------+
|  i-0xxxxxxxxxxxxxxx |  running |  t3.micro    |
+---------------------+----------+--------------+

========== LAMBDA FUNCTIONS ==========
----------------------------------------
|             ListFunctions            |
+-----------------------+--------------+
|  example-function     |  python3.11  |
+-----------------------+--------------+

========== IAM USERS ==========
-----------------------------------------------
|                  ListUsers                  |
+---------------------+-----------------------+
|  example-user-1     |  2026-11-29T14:33:42Z |
+---------------------+-----------------------+
```

---

## Troubleshooting

During the lab, the following real-world issues were encountered and resolved:

| # | Problem | Root Cause | Resolution |
| :--- | :--- | :--- | :--- |
| **1** | `aws: command not found` | AWS CLI was not pre-installed on the Ubuntu EC2 AMI. | Installed AWS CLI using `sudo apt update && sudo apt install awscli -y`. |
| **2** | `Unable to locate credentials` | No AWS credentials or local profile existed on the EC2 instance. | Attached the `EC2-SSM-Role` IAM instance profile to the EC2 instance and removed `--profile learning` so AWS CLI uses temporary STS credentials automatically. |
| **3** | `AccessDenied` on S3 (`aws s3 ls`) | `EC2-SSM-Role` lacked the `s3:ListAllMyBuckets` permission. | Added `"s3:ListAllMyBuckets"` to the `AWSResourceTrackerReadOnly` inline policy. |
| **4** | `UnauthorizedOperation` on EC2 | `EC2-SSM-Role` lacked the `ec2:DescribeInstances` permission. | Added `"ec2:DescribeInstances"` to the inline IAM policy. |
| **5** | `AccessDeniedException` on Lambda | `EC2-SSM-Role` lacked the `lambda:ListFunctions` permission. | Added `"lambda:ListFunctions"` to the inline IAM policy. |
| **6** | `AccessDenied` on IAM (`aws iam list-users`) | `EC2-SSM-Role` lacked the `iam:ListUsers` permission. | Added `"iam:ListUsers"` to the inline IAM policy. |
| **7** | Incorrect AWS CLI Lambda command | Used singular `aws lambda list-function` instead of plural. | Corrected the command to `aws lambda list-functions`. |
| **8** | SSH key authentication failure | Mismatch in key pair, SSH username, or instance public IP. | Verified the correct `.pem` private key, confirmed the Ubuntu AMI username (`ubuntu`), checked the instance's current public IP, and verified SSH client configuration in MobaXterm. |

---

## Screenshots

All screenshots below have been inspected and redacted to remove AWS Account IDs, public/private IP addresses, and instance IDs.

### Available Verified Screenshots

1. **Bash Script Contents (`aws_resource_tracker.sh`)**  
   ![Bash Script Contents](screenshots/bash-script-contents.png)

2. **IAM Role (`EC2-SSM-Role`) and Least-Privilege Inline Policy**  
   ![IAM Role Configuration](screenshots/iam-role.png)

3. **Script Execution (S3, EC2, and IAM Output; Lambda Troubleshooting State)**  
   *Shows S3 bucket, EC2 instance table, and IAM users table succeeding, alongside the `AccessDeniedException` on Lambda encountered before `lambda:ListFunctions` was added.*  
   ![Script Execution Output](screenshots/script-execution.png)

4. **Troubleshooting: `aws: command not found`**  
   ![AWS CLI Not Found](screenshots/aws-cli-not-found.png)

5. **Troubleshooting: `AccessDenied` Before Updating IAM Policy**  
   ![IAM Access Denied](screenshots/iam-access-denied.png)

### Missing Screenshots (Placeholders)

The following screenshots were not captured during the lab session and are noted as placeholders:

- `[Placeholder: screenshots/ec2-instance.png — AWS EC2 Console showing the running t3.micro Ubuntu instance]`
- `[Placeholder: screenshots/aws-cli-installation.png — Terminal output of sudo apt install awscli -y and aws --version]`
- `[Placeholder: screenshots/sts-identity.png — Terminal output of aws sts get-caller-identity confirming EC2-SSM-Role]`

---

## Security Best Practices

- **No Static Credentials:** Never store AWS access keys or secret keys inside EC2 instances or commit `.aws/` files to version control.
- **Least Privilege:** Scope IAM policies strictly to required read-only actions (`s3:ListAllMyBuckets`, `ec2:DescribeInstances`, `lambda:ListFunctions`, `iam:ListUsers`) rather than `AdministratorAccess`.
- **`.gitignore` Protection:** Configured `.gitignore` to exclude `.pem`, `.ppk`, `.env`, and AWS credential files from Git commits.
- **Redaction Before Publishing:** Redact AWS account IDs, IP addresses, and instance IDs from documentation and screenshots before pushing to public repositories.

---

## Learning Outcomes

- Hands-on experience launching and connecting to an Ubuntu EC2 instance from Windows using MobaXterm and SSH.
- Understanding how EC2 Instance Profiles and IAM Roles deliver temporary credentials via STS without static keys.
- Practical Bash scripting with AWS CLI `--query` (JMESPath) filters and `--output table` formatting.
- Reading and resolving real AWS IAM authorization errors (`AccessDenied`, `UnauthorizedOperation`, `AccessDeniedException`).

---

## Future Improvements

- Add command-line flags or arguments to query multiple AWS regions dynamically.
- Export the inventory output to timestamped `.txt` or `.csv` log files for historical tracking.
- Schedule automated execution using `cron` on the EC2 instance.
- Expand coverage to additional AWS services such as Amazon RDS or Amazon VPC.

---

## Author

**Aryan Mathur**  
GitHub: [ARYAN-897](https://github.com/ARYAN-897)
