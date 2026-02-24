# AWS Infrastructure Automation with Terraform

Terraform
AWS
Docker

##  The Victory: Me: 1 | Terraform: 0
If you are just starting, I know exactly how you feel. Terraform can feel like a mountain when you first look at it. This project represents my journey from "it's stressful" to "I cracked the code." I didn't just build a server; I built a secure, automated environment from scratch.

##  The Scenario
As a **Junior Cloud Engineer**, I was tasked with deploying a containerized web application. While the AWS Console is great for learning, a real-world production environment requires **Infrastructure as Code (IaC)** for speed, security, and reliability.

---

##  Why Terraform vs. Manual "Click-Ops"?
In this project, I moved away from "clicking buttons" in the AWS Console. Here is why Terraform is the superior choice for Cloud Engineers:

1. **Avoid "Human Error":** When clicking manually, it’s easy to forget a Security Group rule or select the wrong VPC. Terraform ensures the setup is exactly the same every time.
2. **Speed & Scalability:** Manually creating a VPC, 3 subnets, and an EC2 might take 15 minutes. With Terraform, I can deploy it in **60 seconds** with one command.
3. **Self-Documentation:** My code *is* my documentation. Anyone can read my `.tf` files and know exactly how the network is built without hunting through the AWS Console.
4. **The "Destroy" Button:** In the console, deleting resources is tedious and you often leave things behind (costing money). With `terraform destroy`, every single resource is wiped clean instantly.
5. **Version Control:** I can track changes in Git. If I break something, I can simply "undo" by reverting to a previous commit.

---

##  Architecture Overview
This project provisions a complete AWS networking stack:
*   **VPC:** A dedicated Virtual Private Cloud.
*   **Internet Gateway (IGW):** Connecting the VPC to the internet.
*   **Networking:** Custom Route Tables and Public Subnets.
*   **Security:** Security Groups locked to my specific local IP (Port 22) and open for Web traffic (Port 80).
*   **Compute:** EC2 Instance running **Docker**, bootstrapped via `userdata.tpl`.

---
<img width="692" height="583" alt="terraform 1st drawio" src="https://github.com/user-attachments/assets/298c2874-1418-410e-8eca-9861dc8572a3" />

##  File Structure


| File | Description |
| :--- | :--- |
| `main.tf` | The core logic for VPC, Subnets, and EC2. |
| `variables.tf` | Defined inputs for flexibility and reusability. |
| `terraform.tfvars` | Stores specific values like my IP and AWS region. |
| `userdata.tpl` | The magic script that installs Docker and runs the container on boot. |
| `datasources.tf` | Automatically finds the latest Ubuntu AMI so the code never gets outdated. |

---

## Quick Start

1. **Initialize Terraform:**
   ```bash
   terraform init
2. **Plan the Build:**
    ```bash
   terraform plan

3. **Deploy:**
   ```bash
   terraform apply -auto-approve

4. **Cleanup**
To avoid unexpected AWS bills:
      ```bash
        terraform destroy

Check out the full article on <a href = "https://medium.com/@RealKingHubs/how-i-conquered-aws-with-terraform-me-1-terraform-0-a27b1dcaac69">Medium</a>  | <a href = "https://realkinghubs-blog.hashnode.dev/from-console-to-configuration-building-a-secure-aws-stack-with-terraform">HashNode</a>
