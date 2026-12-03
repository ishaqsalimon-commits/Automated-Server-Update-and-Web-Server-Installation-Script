
#!/bin/bash

# Automated Server Update and Web Server Installation
# Management server: server1

set -uo pipefail

DEFAULT_SERVERS=(
    "192.168.56.11"
    "192.168.56.12"
    "192.168.56.13"
    "192.168.56.14"
    "192.168.56.15"
)

# Allow specific server IPs to be supplied as arguments.
if [ "$#" -gt 0 ]; then
    SERVERS=("$@")
else
    SERVERS=("${DEFAULT_SERVERS[@]}")
fi

LOG_FILE="/vagrant/logs/deployment_$(date +%Y%m%d_%H%M%S).log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

deploy_server() {
    local SERVER="$1"

    log "Starting deployment on $SERVER"

    if ssh -o BatchMode=yes -o ConnectTimeout=10 \
        "vagrant@$SERVER" 'bash -s' 2>&1 <<'REMOTE' | tee -a "$LOG_FILE"
set -Eeuo pipefail

export DEBIAN_FRONTEND=noninteractive

echo "Updating package lists..."
sudo -n apt-get update

echo "Upgrading installed packages..."
sudo -n apt-get upgrade -y \
    -o Dpkg::Options::="--force-confold"

echo "Installing Apache2..."
sudo -n apt-get install -y apache2

echo "Configuring Apache to use port 8080..."
sudo -n sed -i 's/^Listen 80$/Listen 8080/' \
    /etc/apache2/ports.conf

sudo -n sed -i 's/<VirtualHost \*:80>/<VirtualHost *:8080>/' \
    /etc/apache2/sites-available/000-default.conf

echo "Checking Apache configuration..."
sudo -n apache2ctl configtest

echo "Enabling and restarting Apache..."
sudo -n systemctl enable apache2
sudo -n systemctl restart apache2

echo "Installing Nginx..."
sudo -n apt-get install -y nginx

echo "Enabling and restarting Nginx..."
sudo -n systemctl enable nginx
sudo -n systemctl restart nginx

echo "Verifying Apache..."
sudo -n systemctl is-active --quiet apache2

echo "Verifying Nginx..."
sudo -n systemctl is-active --quiet nginx

echo "Checking listening ports..."
sudo -n ss -tlnp | grep -E ':80 |:8080 '

echo "SUCCESS: Apache and Nginx are running."
REMOTE
    then
        log "SUCCESS: Deployment completed on $SERVER"
        return 0
    else
        log "ERROR: Deployment failed on $SERVER"
        return 1
    fi
}

SUCCESS=0
FAILED=0

for SERVER in "${SERVERS[@]}"; do
    if deploy_server "$SERVER"; then
        ((SUCCESS+=1))
    else
        ((FAILED+=1))
    fi
done

log "Deployment summary: $SUCCESS successful, $FAILED failed."

if [ "$FAILED" -gt 0 ]; then
    exit 1
fi

exit 0


