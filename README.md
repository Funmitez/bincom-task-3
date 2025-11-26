📦 Serverless S3 → Lambda → DynamoDB Pipeline (Terraform)

This project demonstrates a serverless architecture built on AWS using the following services:

Amazon S3 – File storage and event trigger

AWS Lambda – Processes S3 events and extracts file metadata

Amazon DynamoDB – Stores file details

IAM Roles & Policies – Permissions for Lambda

Terraform – Infrastructure provisioning (IaC)

When a file is uploaded to the S3 bucket, AWS Lambda is automatically triggered. The Lambda function extracts the bucket name and object key and stores them in a DynamoDB table.

📘 Architecture Overview
Architecture Diagram (ASCII)
            +----------------------+
            |       Client         |
            | (Uploads a File)     |
            +----------+-----------+
                       |
                       v
            +----------------------+
            |      S3 Bucket       |
            | (Triggers Lambda)    |
            +----------+-----------+
                       |
                       v
            +----------------------+
            |   AWS Lambda Func    |
            |  (Reads Event Data)  |
            +----------+-----------+
                       |
                       v
            +----------------------+
            |    DynamoDB Table    |
            | (Store File Details) |
            +----------------------+

Optional: Architecture Image Placeholder

If you want to upload a PNG later, add it here:

![Architecture Diagram](architecture.png)

🛠 Technologies Used

AWS Lambda

Amazon S3

Amazon DynamoDB

AWS IAM

Terraform

Python 3.9

📂 Project Structure
.
├── lambda/
│   └── lambda_function.py
├── main.tf
├── variables.tf
├── outputs.tf
├── README.md

🧩 Lambda Function Code
import json
import boto3
import os

dynamodb = boto3.resource('dynamodb')
table_name = os.environ['TABLE_NAME']
table = dynamodb.Table(table_name)

def lambda_handler(event, context):
    for record in event['Records']:
        s3_bucket = record['s3']['bucket']['name']
        s3_object = record['s3']['object']['key']

        table.put_item(
            Item={
                'id': s3_object,
                'bucket': s3_bucket
            }
        )
    return {
        'statusCode': 200,
        'body': json.dumps('Success')
    }

⚙️ How to Deploy (Terraform)
1. Initialize Terraform
terraform init

2. Review the Deployment Plan
terraform plan

3. Apply Infrastructure
terraform apply

🧪 Testing the Workflow
✔ Step 1: Upload a File to S3

Go to → S3 Console → Your Bucket → Upload

✔ Step 2: Validate Lambda Execution

Check CloudWatch logs:

CloudWatch → Log groups → /aws/lambda/<your-function-name>


You should see "Success".

✔ Step 3: Confirm DynamoDB Entry

Go to:

DynamoDB → Tables → <your-table> → Items


You should see an item like:

id: test.txt
bucket: your-bucket-name

📌 Key Features

Event-driven serverless architecture

Automatic metadata storage

Fully managed (no servers to maintain)

Terraform IaC for reproducible deployments

📜 Conclusion

This project demonstrates a complete event-driven serverless pipeline using AWS Lambda, S3, and DynamoDB. Terraform automates the entire deployment, making the solution scalable, efficient, and maintainable.