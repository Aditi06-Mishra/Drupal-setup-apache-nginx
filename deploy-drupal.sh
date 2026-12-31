#!/bin/bash
set -e

# ==========================================
# Drupal Apache + Nginx One-Command Deployment
# CloudShell -> EC2 -> Drupal
# ==========================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REGION="ap-southeast-2"
if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
    KEY_FILE="$(eval echo "~$SUDO_USER")/wordpress-cloudshell-key.pem"
else
    KEY_FILE="$HOME/wordpress-cloudshell-key.pem"
fi
SSH_USER="ubuntu"

echo "=========================================="
echo " Drupal Apache + Nginx Deployment"
echo "=========================================="

# ------------------------------------------
# Step 1: Check required files
# ------------------------------------------

echo
echo "[1/8] Checking required files..."

if [ ! -f "$KEY_FILE" ]; then
    echo "ERROR: SSH key not found:"
    echo "$KEY_FILE"
    exit 1
fi

if [ ! -f "$PROJECT_DIR/config/variables.sh" ]; then
    echo "ERROR: Configuration file not found."
    exit 1
fi

if [ ! -d "$PROJECT_DIR/scripts" ]; then
    echo "ERROR: scripts directory not found."
    exit 1
fi

chmod 400 "$KEY_FILE"
chmod +x "$PROJECT_DIR"/scripts/*.sh

echo "Required files found."

# ------------------------------------------
# Step 2: Load configuration
# ------------------------------------------

echo
echo "[2/8] Loading configuration..."

source "$PROJECT_DIR/config/variables.sh"

echo "Configuration loaded."

# ------------------------------------------
# Step 3: Find or start EC2
# ------------------------------------------

echo
echo "[3/8] Finding EC2 instance..."

INSTANCE_ID="$(aws ec2 describe-instances \
    --region "$REGION" \
    --filters \
        "Name=tag:Name,Values=Drupal-Server" \
        "Name=instance-state-name,Values=pending,running,stopping,stopped" \
    --query 'Reservations[0].Instances[0].InstanceId' \
    --output text)"

if [ -z "$INSTANCE_ID" ] || [ "$INSTANCE_ID" = "None" ]; then
    echo "No existing Drupal-Server instance found."
    echo "Creating a new EC2 instance..."
    echo

    CREATE_EC2_SCRIPT="$PROJECT_DIR/cloud-shell/create-ec2.sh"

    if [ ! -x "$CREATE_EC2_SCRIPT" ]; then
        echo "ERROR: EC2 creation script not found or not executable:"
        echo "$CREATE_EC2_SCRIPT"
        exit 1
    fi

    "$CREATE_EC2_SCRIPT"

    echo
    echo "Re-checking for the newly created Drupal-Server instance..."

    INSTANCE_ID="$(aws ec2 describe-instances         --region "$REGION"         --filters             "Name=tag:Name,Values=Drupal-Server"             "Name=instance-state-name,Values=pending,running,stopping,stopped"         --query 'Reservations[0].Instances[0].InstanceId'         --output text)"

    if [ -z "$INSTANCE_ID" ] || [ "$INSTANCE_ID" = "None" ]; then
        echo "ERROR: Newly created Drupal-Server instance could not be found."
        exit 1
    fi
fi

echo "EC2 instance found:"
echo "$INSTANCE_ID"

STATE="$(aws ec2 describe-instances \
    --region "$REGION" \
    --instance-ids "$INSTANCE_ID" \
    --query 'Reservations[0].Instances[0].State.Name' \
    --output text)"

echo "Current state: $STATE"

if [ "$STATE" = "stopped" ]; then
    echo
    echo "Starting EC2 instance..."

    aws ec2 start-instances \
        --region "$REGION" \
        --instance-ids "$INSTANCE_ID" >/dev/null

    aws ec2 wait instance-running \
        --region "$REGION" \
        --instance-ids "$INSTANCE_ID"

    echo "EC2 instance is running."
elif [ "$STATE" = "pending" ]; then
    echo
    echo "Waiting for EC2 instance to become running..."

    aws ec2 wait instance-running \
        --region "$REGION" \
        --instance-ids "$INSTANCE_ID"

    echo "EC2 instance is running."
elif [ "$STATE" = "running" ]; then
    echo "EC2 instance is already running."
else
    echo "ERROR: Unsupported EC2 state: $STATE"
    exit 1
fi

# ------------------------------------------
# Step 4: Get public IP
# ------------------------------------------

echo
echo "[4/8] Getting EC2 public IP..."

EC2_PUBLIC_IP="$(aws ec2 describe-instances \
    --region "$REGION" \
    --instance-ids "$INSTANCE_ID" \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text)"

if [ -z "$EC2_PUBLIC_IP" ] || [ "$EC2_PUBLIC_IP" = "None" ]; then
    echo "ERROR: EC2 does not have a public IP address."
    exit 1
fi

echo "EC2 Public IP: $EC2_PUBLIC_IP"

# ------------------------------------------
# Step 5: Wait for SSH
# ------------------------------------------

echo
echo "[5/8] Waiting for SSH..."

for i in {1..30}; do
    if ssh \
        -i "$KEY_FILE" \
        -o StrictHostKeyChecking=no \
        -o ConnectTimeout=5 \
        -o BatchMode=yes \
        "$SSH_USER@$EC2_PUBLIC_IP" \
        "echo SSH_OK" 2>/dev/null | grep -q SSH_OK; then

        echo "SSH connection successful."
        break
    fi

    if [ "$i" -eq 30 ]; then
        echo "ERROR: SSH connection could not be established."
        exit 1
    fi

    echo "Waiting... attempt $i/30"
    sleep 10
done

# ------------------------------------------
# Step 6: Copy project to EC2
# ------------------------------------------

echo
echo "[6/8] Copying project to EC2..."

ssh \
    -i "$KEY_FILE" \
    -o StrictHostKeyChecking=no \
    "$SSH_USER@$EC2_PUBLIC_IP" \
    "rm -rf /home/$SSH_USER/Drupal-setup-apache-nginx"

scp \
    -i "$KEY_FILE" \
    -o StrictHostKeyChecking=no \
    -r "$PROJECT_DIR" \
    "$SSH_USER@$EC2_PUBLIC_IP:/home/$SSH_USER/"

echo "Project copied successfully."

# ------------------------------------------
# Step 7: Run deployment scripts ON EC2
# ------------------------------------------

echo
echo "[7/8] Running Drupal deployment ON EC2..."

ssh \
    -i "$KEY_FILE" \
    -o StrictHostKeyChecking=no \
    "$SSH_USER@$EC2_PUBLIC_IP" \
    "sudo bash /home/$SSH_USER/Drupal-setup-apache-nginx/scripts/01-install-nginx.sh && \
     sudo bash /home/$SSH_USER/Drupal-setup-apache-nginx/scripts/02-install-apache.sh && \
     sudo bash /home/$SSH_USER/Drupal-setup-apache-nginx/scripts/03-install-php.sh && \
     sudo bash /home/$SSH_USER/Drupal-setup-apache-nginx/scripts/04-install-composer.sh && \
     sudo bash /home/$SSH_USER/Drupal-setup-apache-nginx/scripts/05-create-database.sh && \
     sudo bash /home/$SSH_USER/Drupal-setup-apache-nginx/scripts/06-install-drupal.sh && \
     sudo bash /home/$SSH_USER/Drupal-setup-apache-nginx/scripts/07-configure-nginx.sh && \
     sudo bash /home/$SSH_USER/Drupal-setup-apache-nginx/scripts/08-configure-apache.sh && \
     sudo bash /home/$SSH_USER/Drupal-setup-apache-nginx/scripts/09-set-permissions.sh && \
     sudo bash /home/$SSH_USER/Drupal-setup-apache-nginx/scripts/10-test-deployment.sh"

# ------------------------------------------
# Step 8: Final output
# ------------------------------------------

echo
echo "[8/8] Deployment process completed."
echo
echo "=========================================="
echo " Drupal Deployment Finished"
echo "=========================================="
echo
echo "EC2 Instance : $INSTANCE_ID"
echo "EC2 Public IP: $EC2_PUBLIC_IP"
echo
echo "Nginx:"
echo "http://$EC2_PUBLIC_IP:${NGINX_PORT}"
echo
echo "Drupal:"
echo "http://$EC2_PUBLIC_IP:${NGINX_PORT}/user/login"
echo
echo "Apache:"
echo "http://$EC2_PUBLIC_IP:${APACHE_PORT}"
echo
