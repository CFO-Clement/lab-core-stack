#!/bin/bash

# Lab-Core Infrastructure Deployment Script
# Usage: ./scripts/deploy.sh [phase] [service]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="lab-core"
COMPOSE_FILE="docker-compose.yml"

# Functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_prerequisites() {
    log_info "Checking prerequisites..."
    
    # Check if Docker is running
    if ! docker info > /dev/null 2>&1; then
        log_error "Docker is not running or not accessible"
        exit 1
    fi
    
    # Check if Docker Swarm is initialized
    if ! docker node ls > /dev/null 2>&1; then
        log_error "Docker Swarm is not initialized"
        log_info "Initialize swarm with: docker swarm init"
        exit 1
    fi
    
    # Check if .env file exists
    if [ ! -f .env ]; then
        log_error ".env file not found"
        log_info "Copy .env.example to .env and configure your values"
        exit 1
    fi
    
    # Load environment variables
    log_info "Loading environment variables from .env..."
    set -a
    source .env
    set +a
    
    log_success "Prerequisites check passed"
}

create_networks() {
    log_info "Creating Docker networks..."
    
    networks=("traefik" "monitoring" "security" "app-network")
    
    for network in "${networks[@]}"; do
        if ! docker network ls --format "{{.Name}}" | grep -q "^${network}$"; then
            docker network create --driver overlay --attachable $network
            log_success "Created network: $network"
        else
            log_info "Network already exists: $network"
        fi
    done
}

create_directories() {
    log_info "Creating required directories..."
    
    directories=(
        "data/traefik/certificates"
        "data/prometheus"
        "data/grafana"
        "data/loki"
        "data/registry"
        "data/portainer"
        "data/vaultwarden"
        "data/authelia"
        "data/uptime-kuma"
        "data/ntfy"
        "logs"
    )
    
    for dir in "${directories[@]}"; do
        mkdir -p "$dir"
        log_success "Created directory: $dir"
    done
    
    # Set proper permissions
    chmod 600 data/traefik/certificates 2>/dev/null || true
    chown -R 472:472 data/grafana 2>/dev/null || true
    chown -R 65534:65534 data/prometheus 2>/dev/null || true
}

deploy_stack() {
    log_info "Deploying Lab-Core infrastructure stack..."
    docker stack deploy -c $COMPOSE_FILE $STACK_NAME
    log_success "Stack deployment completed"
}

update_stack() {
    log_info "Updating Lab-Core infrastructure stack..."
    docker stack deploy -c $COMPOSE_FILE $STACK_NAME
    log_success "Stack update completed"
}

show_status() {
    log_info "Stack Status:"
    docker stack services $STACK_NAME
    echo
    log_info "Service Status:"
    docker stack ps $STACK_NAME --no-trunc
}

show_logs() {
    local service=$1
    if [ -n "$service" ]; then
        log_info "Showing logs for service: $service"
        docker service logs ${STACK_NAME}_${service} --follow
    else
        log_error "Please specify a service name"
        echo "Available services:"
        docker stack services $STACK_NAME --format "{{.Name}}" | sed "s/${STACK_NAME}_//g"
    fi
}

remove_stack() {
    log_warning "Removing stack: $STACK_NAME"
    read -p "Are you sure? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        docker stack rm $STACK_NAME
        log_success "Stack removed"
    else
        log_info "Stack removal cancelled"
    fi
}

show_help() {
    echo "Lab-Core Infrastructure Deployment Script"
    echo
    echo "Usage: $0 [command] [options]"
    echo
    echo "Commands:"
    echo "  deploy               Deploy the entire infrastructure stack"
    echo "  update               Update the infrastructure stack"
    echo "  status               Show stack status"
    echo "  logs [service]       Show logs for specific service"
    echo "  remove               Remove the entire stack"
    echo "  help                 Show this help message"
    echo
    echo "Examples:"
    echo "  $0 deploy            # Deploy entire stack"
    echo "  $0 update            # Update existing stack"
    echo "  $0 status           # Show current status"
    echo "  $0 logs prometheus  # Show Prometheus logs"
    echo "  $0 remove           # Remove stack"
}

# Main execution
case "${1:-help}" in
    deploy)
        check_prerequisites
        create_networks
        create_directories
        deploy_stack
        show_status
        ;;
    update)
        check_prerequisites
        update_stack
        show_status
        ;;
    status)
        show_status
        ;;
    logs)
        show_logs "$2"
        ;;
    remove)
        remove_stack
        ;;
    help|*)
        show_help
        ;;
esac