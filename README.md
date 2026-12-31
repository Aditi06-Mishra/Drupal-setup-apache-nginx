# Drupal Apache + Nginx Deployment on AWS

Automated Drupal deployment on Ubuntu EC2 using AWS CloudShell.

## Architecture

```text
AWS CloudShell
      |
      v
Ubuntu EC2
      |
      +-------------------+
      |                   |
   Nginx:8084         Apache:8085
      |                   |
      +---------+---------+
                |
             PHP-FPM 8.3
                |
             Drupal
                |
             MariaDB
```

## Ports

- SSH: 22
- Nginx: 8084
- Apache: 8085

## Main Deployment Command

```bash
sudo bash deploy-drupal.sh
```

The main script creates or reuses the Drupal EC2 instance, waits for SSH, copies the project to EC2, runs all installation and configuration scripts, and performs deployment tests.

## Drupal URLs

Nginx:
```text
http://EC2-PUBLIC-IP:8084
```

Drupal Login:
```text
http://EC2-PUBLIC-IP:8084/user/login
```

Apache:
```text
http://EC2-PUBLIC-IP:8085
```

## Verification

Run from CloudShell after deployment:

```bash
curl -sS -o /dev/null -w "NGINX_HOME=%{http_code}\n" http://EC2-PUBLIC-IP:8084/
curl -sS -o /dev/null -w "NGINX_LOGIN=%{http_code}\n" http://EC2-PUBLIC-IP:8084/user/login
curl -sS -o /dev/null -w "APACHE_HOME=%{http_code}\n" http://EC2-PUBLIC-IP:8085/
curl -sS -o /dev/null -w "APACHE_LOGIN=%{http_code}\n" http://EC2-PUBLIC-IP:8085/user/login
```

Expected result: all four endpoints return HTTP 200.

## Project Structure

- `deploy-drupal.sh` - main CloudShell deployment script
- `cloud-shell/create-ec2.sh` - creates the EC2 instance
- `config/variables.sh` - deployment configuration
- `config/nginx/drupal.conf` - Nginx configuration
- `config/apache/drupal.conf` - Apache configuration
- `scripts/01-install-nginx.sh` - installs Nginx
- `scripts/02-install-apache.sh` - installs Apache
- `scripts/03-install-php.sh` - installs PHP 8.3 and PHP-FPM
- `scripts/04-install-composer.sh` - installs Composer
- `scripts/05-create-database.sh` - creates MariaDB database and user
- `scripts/06-install-drupal.sh` - installs Drupal
- `scripts/07-configure-nginx.sh` - configures Nginx
- `scripts/08-configure-apache.sh` - configures Apache
- `scripts/09-set-permissions.sh` - sets Drupal permissions
- `scripts/10-test-deployment.sh` - tests the deployment

## CloudShell vs EC2

Run the main command from AWS CloudShell:

```bash
sudo bash deploy-drupal.sh
```

The deployment script handles the EC2-side installation automatically. The individual scripts under `scripts/` are executed on the EC2 server by the main deployment script.

## Requirements

- AWS CloudShell
- AWS CLI access
- An EC2 key pair named `wordpress-cloudshell-key`
- Ubuntu 24.04 EC2
- AWS region `ap-southeast-2`

## GitHub

Repository: Aditi06-Mishra/Drupal-setup-apache-nginx
