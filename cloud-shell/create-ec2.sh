#!/bin/bash
set -e

REGION="ap-southeast-2"
AMI_ID="ami-08db530dfbc390a60"
INSTANCE_TYPE="t3.micro"
KEY_NAME="wordpress-cloudshell-key"
SUBNET_ID="subnet-05333041f234a3178"
VPC_ID="vpc-01d6b8c7cc91d2b8d"
SECURITY_GROUP_NAME="Drupal-Server-SG"

echo "=========================================="
echo " Creating Drupal EC2 instance"
echo "=========================================="

echo
echo "[1/5] Checking security group..."

SG_ID="$(aws ec2 describe-security-groups \
    --region "$REGION" \
    --filters \
        "Name=vpc-id,Values=$VPC_ID" \
        "Name=group-name,Values=$SECURITY_GROUP_NAME" \
    --query 'SecurityGroups[0].GroupId' \
    --output text)"

if [ -z "$SG_ID" ] || [ "$SG_ID" = "None" ]; then
    SG_ID="$(aws ec2 create-security-group \
        --region "$REGION" \
        --group-name "$SECURITY_GROUP_NAME" \
        --description "Security group for Drupal Server" \
        --vpc-id "$VPC_ID" \
        --query 'GroupId' \
        --output text)"

    echo "Created security group: $SG_ID"
else
    echo "Using existing security group: $SG_ID"
fi

echo
echo "[2/5] Configuring security group..."

for PORT in 22 80 8084 8085; do
    aws ec2 authorize-security-group-ingress \
        --region "$REGION" \
        --group-id "$SG_ID" \
        --protocol tcp \
        --port "$PORT" \
        --cidr 0.0.0.0/0 2>/dev/null || true
done

echo "Security group configured."

echo
echo "[3/5] Launching EC2..."

INSTANCE_ID="$(aws ec2 run-instances \
    --region "$REGION" \
    --image-id "$AMI_ID" \
    --instance-type "$INSTANCE_TYPE" \
    --key-name "$KEY_NAME" \
    --subnet-id "$SUBNET_ID" \
    --security-group-ids "$SG_ID" \
    --associate-public-ip-address \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=Drupal-Server}]' \
    --query 'Instances[0].InstanceId' \
    --output text)"

echo "Created instance: $INSTANCE_ID"

echo
echo "[4/5] Waiting for EC2 to become running..."

aws ec2 wait instance-running \
    --region "$REGION" \
    --instance-ids "$INSTANCE_ID"

echo "EC2 instance is running."

echo
echo "[5/5] Getting public IP..."

PUBLIC_IP="$(aws ec2 describe-instances \
    --region "$REGION" \
    --instance-ids "$INSTANCE_ID" \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text)"

if [ -z "$PUBLIC_IP" ] || [ "$PUBLIC_IP" = "None" ]; then
    echo "ERROR: EC2 instance does not have a public IP address."
    echo "Check the subnet public-IP setting and instance networking."
    exit 1
fi

echo
echo "=========================================="
echo " EC2 creation completed"
echo "=========================================="
echo
echo "Instance ID : $INSTANCE_ID"
echo "Public IP   : $PUBLIC_IP"
echo "Security SG : $SG_ID"
echo
