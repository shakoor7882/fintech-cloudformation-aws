#!/bin/bash
set -e

echo "🚀 Creating FinTech CloudFormation AWS Repository..."

# -------------------------------
# Directory Structure
# -------------------------------
mkdir -p architecture
mkdir -p .github/workflows
mkdir -p cloudformation/{networking,security,rds,ecs,eks,serverless}
mkdir -p scripts

# -------------------------------
# README
# -------------------------------
cat <<EOF > README.md
# FinTech CloudFormation on AWS

This repository provides a **FinTech-grade reference architecture** using **AWS CloudFormation**.

## Covered Services
- ECS (Fargate)
- EKS (Kubernetes)
- RDS (PostgreSQL)
- Lambda
- API Gateway
- ACM
- ALB
- IAM
- Secrets Manager

## Purpose
Built for **AWS Community Builder** knowledge sharing:
- Infrastructure as Code (IaC)
- Secure FinTech workloads
- Multiple compute models comparison

## Deployment
All infrastructure is deployed using CloudFormation templates.
EOF

# -------------------------------
# GitHub Actions
# -------------------------------
cat <<EOF > .github/workflows/deploy-cloudformation.yml
name: Deploy FinTech Infrastructure

on:
  push:
    branches: [ "main" ]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Configure AWS Credentials
        uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/GitHubOIDC
          aws-region: us-east-1

      - name: Deploy Root Stack
        run: |
          aws cloudformation deploy \
            --template-file cloudformation/root.yaml \
            --stack-name fintech-platform
EOF

# -------------------------------
# Root Stack
# -------------------------------
cat <<EOF > cloudformation/root.yaml
AWSTemplateFormatVersion: '2010-09-09'
Description: FinTech Platform Root Stack

Resources:
  Networking:
    Type: AWS::CloudFormation::Stack
    Properties:
      TemplateURL: networking/vpc.yaml

  Security:
    Type: AWS::CloudFormation::Stack
    Properties:
      TemplateURL: security/iam.yaml
EOF

# -------------------------------
# VPC
# -------------------------------
cat <<EOF > cloudformation/networking/vpc.yaml
AWSTemplateFormatVersion: '2010-09-09'
Description: FinTech VPC

Resources:
  VPC:
    Type: AWS::EC2::VPC
    Properties:
      CidrBlock: 10.0.0.0/16
      EnableDnsSupport: true
      EnableDnsHostnames: true
EOF

# -------------------------------
# ALB
# -------------------------------
cat <<EOF > cloudformation/networking/alb.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  ALB:
    Type: AWS::ElasticLoadBalancingV2::LoadBalancer
    Properties:
      Scheme: internet-facing
      Subnets: []
EOF

# -------------------------------
# Security Groups
# -------------------------------
cat <<EOF > cloudformation/networking/security-groups.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  AppSG:
    Type: AWS::EC2::SecurityGroup
    Properties:
      GroupDescription: App Security Group
      VpcId: dummy
EOF

# -------------------------------
# IAM
# -------------------------------
cat <<EOF > cloudformation/security/iam.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  ECSTaskRole:
    Type: AWS::IAM::Role
    Properties:
      AssumeRolePolicyDocument:
        Version: '2012-10-17'
        Statement:
          - Effect: Allow
            Principal:
              Service: ecs-tasks.amazonaws.com
            Action: sts:AssumeRole
EOF

# -------------------------------
# ACM
# -------------------------------
cat <<EOF > cloudformation/security/acm.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  FinTechCert:
    Type: AWS::CertificateManager::Certificate
    Properties:
      DomainName: fintech.example.com
      ValidationMethod: DNS
EOF

# -------------------------------
# Secrets Manager
# -------------------------------
cat <<EOF > cloudformation/security/secrets.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  DBSecret:
    Type: AWS::SecretsManager::Secret
    Properties:
      Name: fintech/db
      SecretString: '{"username":"fintech","password":"ChangeMe"}'
EOF

# -------------------------------
# RDS
# -------------------------------
cat <<EOF > cloudformation/rds/rds-postgres.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  FinTechDB:
    Type: AWS::RDS::DBInstance
    Properties:
      Engine: postgres
      DBInstanceClass: db.t3.micro
      AllocatedStorage: 20
      MasterUsername: fintech
      MasterUserPassword: ChangeMe
      PubliclyAccessible: false
EOF

# -------------------------------
# ECS
# -------------------------------
cat <<EOF > cloudformation/ecs/ecs-cluster.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  ECSCluster:
    Type: AWS::ECS::Cluster
    Properties:
      ClusterName: fintech-ecs
EOF

cat <<EOF > cloudformation/ecs/ecs-task.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  TaskDef:
    Type: AWS::ECS::TaskDefinition
    Properties:
      Cpu: 256
      Memory: 512
      NetworkMode: awsvpc
      RequiresCompatibilities: [FARGATE]
      ContainerDefinitions:
        - Name: fintech-app
          Image: nginx
          PortMappings:
            - ContainerPort: 80
EOF

cat <<EOF > cloudformation/ecs/ecs-service.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  ECSService:
    Type: AWS::ECS::Service
    Properties:
      DesiredCount: 2
EOF

# -------------------------------
# EKS
# -------------------------------
cat <<EOF > cloudformation/eks/eks-cluster.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  EKSCluster:
    Type: AWS::EKS::Cluster
    Properties:
      Name: fintech-eks
      RoleArn: arn:aws:iam::123456789012:role/EKSRole
      ResourcesVpcConfig:
        SubnetIds: []
EOF

cat <<EOF > cloudformation/eks/nodegroup.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  NodeGroup:
    Type: AWS::EKS::Nodegroup
    Properties:
      NodegroupName: fintech-ng
      ClusterName: fintech-eks
      NodeRole: arn:aws:iam::123456789012:role/EKSNodeRole
      Subnets: []
EOF

# -------------------------------
# Serverless
# -------------------------------
cat <<EOF > cloudformation/serverless/lambda.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  FinTechLambda:
    Type: AWS::Lambda::Function
    Properties:
      Runtime: python3.11
      Handler: index.handler
      Role: arn:aws:iam::123456789012:role/LambdaRole
      Code:
        ZipFile: |
          def handler(event, context):
              return {"statusCode":200,"body":"FinTech API OK"}
EOF

cat <<EOF > cloudformation/serverless/api-gateway.yaml
AWSTemplateFormatVersion: '2010-09-09'

Resources:
  FinTechAPI:
    Type: AWS::ApiGateway::RestApi
    Properties:
      Name: fintech-api
EOF

# -------------------------------
# Scripts
# -------------------------------
cat <<EOF > scripts/deploy.sh
#!/bin/bash
aws cloudformation deploy \
--template-file cloudformation/root.yaml \
--stack-name fintech-platform
EOF

chmod +x scripts/deploy.sh

echo "✅ Repository created successfully!"
