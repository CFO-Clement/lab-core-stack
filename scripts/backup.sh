#!/bin/bash

# Lab-Core Backup Script
# Backs up configuration and data volumes (local backup only)

set -e

# Configuration
BACKUP_DIR="./backups"
DATE=$(date +%Y%m%d_%H%M%S)
STACK_NAME="lab-core"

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

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

create_backup_dir() {
    mkdir -p "$BACKUP_DIR/$DATE"
    log_info "Created backup directory: $BACKUP_DIR/$DATE"
}

backup_configs() {
    log_info "Backing up configuration files..."
    cp -r configs/ "$BACKUP_DIR/$DATE/configs/"
    cp docker-compose.yml "$BACKUP_DIR/$DATE/"
    cp .env.example "$BACKUP_DIR/$DATE/"
    # Don't backup .env as it contains secrets
    log_success "Configuration backup completed"
}

backup_volumes() {
    log_info "Backing up Docker volumes..."
    
    volumes=(
        "prometheus_data"
        "grafana_data" 
        "loki_data"
        "registry_data"
        "portainer_data"
        "vaultwarden_data"
        "authelia_data"
    )
    
    for volume in "${volumes[@]}"; do
        volume_name="${STACK_NAME}_${volume}"
        if docker volume ls --format "{{.Name}}" | grep -q "^${volume_name}$"; then
            log_info "Backing up volume: $volume_name"
            docker run --rm -v "${volume_name}:/data" -v "$PWD/$BACKUP_DIR/$DATE:/backup" alpine tar czf "/backup/${volume}.tar.gz" -C /data .
            log_success "Backed up volume: $volume_name"
        else
            log_info "Volume not found, skipping: $volume_name"
        fi
    done
}

backup_data_directories() {
    log_info "Backing up data directories..."
    if [ -d "data" ]; then
        cp -r data/ "$BACKUP_DIR/$DATE/data/"
        log_success "Data directories backup completed"
    fi
}

compress_backup() {
    log_info "Compressing backup..."
    cd "$BACKUP_DIR"
    tar czf "lab-core-backup-$DATE.tar.gz" "$DATE/"
    rm -rf "$DATE/"
    log_success "Backup compressed: lab-core-backup-$DATE.tar.gz"
}

cleanup_old_backups() {
    local retention_days=${1:-30}
    log_info "Cleaning up backups older than $retention_days days..."
    find "$BACKUP_DIR" -name "lab-core-backup-*.tar.gz" -mtime +$retention_days -delete 2>/dev/null || true
    log_success "Cleanup completed"
}

# Main execution
log_info "Starting Lab-Core backup process..."

create_backup_dir
backup_configs
backup_volumes
backup_data_directories
compress_backup
cleanup_old_backups

log_success "Backup process completed successfully!"
log_info "Backup location: $BACKUP_DIR/lab-core-backup-$DATE.tar.gz"