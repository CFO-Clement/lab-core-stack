#!/bin/bash

# UFW Firewall Setup for Lab-Core Infrastructure
# Run this script on your VPS to configure firewall for Docker Swarm

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_info "Configuring UFW firewall for Lab-Core..."

# Allow SSH (make sure we don't lock ourselves out)
ufw allow ssh
log_success "SSH access allowed"

# Allow HTTP and HTTPS (for Traefik)
ufw allow 80/tcp
ufw allow 443/tcp
log_success "HTTP/HTTPS ports allowed"

# Allow Docker Swarm communication
ufw allow 2376/tcp     # Docker daemon TLS
ufw allow 2377/tcp     # Swarm management
ufw allow 7946/tcp     # Swarm node communication
ufw allow 7946/udp     # Swarm node communication
ufw allow 4789/udp     # Overlay network traffic
log_success "Docker Swarm ports allowed"

# Allow internal Docker networks (for inter-container communication)
# Get Docker bridge network range
DOCKER_SUBNET=$(docker network inspect bridge --format='{{range .IPAM.Config}}{{.Subnet}}{{end}}' 2>/dev/null || echo "172.17.0.0/16")
ufw allow from $DOCKER_SUBNET
log_success "Docker bridge network allowed: $DOCKER_SUBNET"

# Allow Docker Swarm overlay networks
# Common Docker Swarm overlay network ranges
ufw allow from 10.0.0.0/8
ufw allow from 172.16.0.0/12
log_success "Docker overlay networks allowed"

# Enable UFW if not already enabled
if ! ufw status | grep -q "Status: active"; then
    log_info "Enabling UFW firewall..."
    echo "y" | ufw enable
    log_success "UFW firewall enabled"
else
    log_info "UFW already enabled"
fi

# Show final status
log_info "Current UFW status:"
ufw status verbose

log_success "Firewall configuration completed!"
log_info "Lab-Core services should now communicate properly"