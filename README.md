# Lab-Core Infrastructure Stack

A comprehensive Docker Swarm-based development infrastructure providing monitoring, security, CI/CD, and utility services for personal or team development environments.

## 🎯 Project Goals

Lab-Core creates a complete development ecosystem that includes:
- **Centralized Monitoring** - Full observability of your infrastructure and applications
- **Security Layer** - Authentication, authorization, and secure credential management  
- **Development Tools** - Container registry, CI/CD pipelines, and automation
- **Operational Tools** - Health monitoring, notifications, and management interfaces

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        INTERNET                                 │
└─────────────────────┬───────────────────────────────────────────┘
                      │
            ┌─────────────────────┐
            │      Traefik        │ ← Reverse Proxy (80/443)
            │   (Load Balancer)   │   Let's Encrypt SSL
            └─────────────────────┘
                      │
    ┌─────────────────┼─────────────────┐
    │                                   │
┌─────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐
│Security │  │ Monitoring  │  │Development  │  │  Utilities  │
│Network  │  │  Network    │  │  Network    │  │  Network    │
└─────────┘  └─────────────┘  └─────────────┘  └─────────────┘
    │              │                │                │
    │              │                │                │
┌─────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐
│Authelia │  │ Prometheus  │  │   Docker    │  │   Dashy     │
│Vaultward│  │   Grafana   │  │  Registry   │  │  IT-Tools   │
└─────────┘  │    Loki     │  │ Woodpecker  │  │ Uptime Kuma │
             │AlertManager │  │   Portainer │  │    Ntfy     │
             └─────────────┘  │     N8N     │  └─────────────┘
                              └─────────────┘
```

## 🚀 Services Overview

### Infrastructure Layer
| Service | Purpose | URL | Description |
|---------|---------|-----|-------------|
| **Traefik** | Reverse Proxy | `traefik.core.labmachine.ovh` | Routes traffic, handles SSL, load balancing |

### Monitoring Stack
| Service | Purpose | URL | Connections |
|---------|---------|-----|-------------|
| **Prometheus** | Metrics Collection | `prometheus.core.labmachine.ovh` | Scrapes all exporters, stores time-series data |
| **Grafana** | Visualization | `grafana.core.labmachine.ovh` | Reads from Prometheus & Loki, displays dashboards |
| **Loki** | Log Aggregation | `loki.core.labmachine.ovh` | Receives logs from Promtail, queried by Grafana |
| **AlertManager** | Alert Routing | `alertmanager.core.labmachine.ovh` | Receives alerts from Prometheus, sends notifications |
| **Node Exporter** | System Metrics | Internal | Exports host metrics to Prometheus |
| **cAdvisor** | Container Metrics | Internal | Exports Docker container metrics to Prometheus |
| **Promtail** | Log Shipping | Internal | Ships logs from containers to Loki |
| **Blackbox Exporter** | Endpoint Monitoring | Internal | Probes external endpoints for Prometheus |

### Security & Authentication
| Service | Purpose | URL | Connections |
|---------|---------|-----|-------------|
| **Authelia** | Single Sign-On | `auth.core.labmachine.ovh` | Integrates with Traefik for authentication |
| **Vaultwarden** | Password Manager | `vault.core.labmachine.ovh` | Standalone Bitwarden server |

### Development Tools
| Service | Purpose | URL | Connections |
|---------|---------|-----|-------------|
| **Docker Registry** | Container Images | `registry.core.labmachine.ovh` | Stores private Docker images |
| **Registry UI** | Registry Interface | `registry-ui.core.labmachine.ovh` | Web UI for Docker Registry |
| **Woodpecker Server** | CI/CD Controller | `ci.core.labmachine.ovh` | Orchestrates CI/CD pipelines |
| **Woodpecker Agent** | CI/CD Worker | Internal | Executes build/deploy jobs |
| **Portainer** | Container Management | `portainer.core.labmachine.ovh` | Docker Swarm management interface |
| **N8N** | Workflow Automation | `n8n.core.labmachine.ovh` | Automates tasks between services |

### Utilities & Tools
| Service | Purpose | URL | Connections |
|---------|---------|-----|-------------|
| **Dashy** | Central Dashboard | `dash.core.labmachine.ovh` | Links to all services |
| **IT-Tools** | Developer Utilities | `tools.core.labmachine.ovh` | Standalone web-based tools |
| **Uptime Kuma** | Service Monitoring | `uptime.core.labmachine.ovh` | Monitors service availability |
| **Ntfy** | Push Notifications | `notifications.core.labmachine.ovh` | Sends notifications from other services |

### Data Layer
| Service | Purpose | Internal URL | Connections |
|---------|---------|--------------|-------------|
| **PostgreSQL** | Primary Database | `postgres:5432` | Used by N8N, Woodpecker, Authelia |
| **Redis** | Cache & Sessions | `redis:6379` | Used by Authelia, caching layer |

## 🔗 Service Interconnections

### Data Flow
1. **Monitoring Pipeline**: 
   - Exporters → Prometheus → Grafana (visualization)
   - Applications → Promtail → Loki → Grafana (logs)
   - Prometheus → AlertManager → Ntfy (alerts)

2. **CI/CD Pipeline**:
   - Git Push → Woodpecker → Docker Build → Registry → Deploy

3. **Authentication Flow**:
   - User → Traefik → Authelia → Protected Service
   - Credentials stored in Vaultwarden

### Network Isolation
- **traefik**: Public-facing services only
- **monitoring**: Metrics collection and visualization
- **security**: Authentication and credential services
- **app-network**: General application communication

## 📋 Prerequisites

- Docker Swarm cluster (single node or multi-node)
- Domain with DNS control (subdomains required)
- Server with minimum 4GB RAM, 20GB storage
- SSL certificates handled automatically via Let's Encrypt

## 🚀 Quick Start

1. **Clone & Configure**:
```bash
git clone <repository-url> lab-core
cd lab-core
cp .env.example .env
# Edit .env with your configuration
```

2. **Initialize Swarm** (if not already done):
```bash
docker swarm init
```

3. **Deploy Stack**:
```bash
./scripts/deploy.sh deploy
```

4. **Verify Deployment**:
```bash
docker stack services lab-core
```

## 🔧 Configuration

### Required Environment Variables
See `CREDENTIALS.md` for complete setup guide including:
- Domain configuration (23+ subdomains)
- Service passwords and tokens
- GitHub OAuth setup for CI/CD
- SMTP configuration for notifications

### DNS Setup
Configure these A records pointing to your server:
```
*.core.labmachine.ovh → YOUR_SERVER_IP
```

Or individual subdomains (see CREDENTIALS.md for complete list).

## 📊 What You Get

### Monitoring & Observability
- **Real-time Dashboards**: System metrics, container stats, application performance
- **Centralized Logs**: All container logs searchable in one place
- **Proactive Alerts**: Email/webhook notifications for issues
- **Uptime Monitoring**: Track service availability and response times

### Development Workflow
- **Private Registry**: Secure storage for your container images
- **CI/CD Automation**: Automated build/test/deploy pipelines
- **Container Management**: Web-based Docker Swarm administration
- **Workflow Automation**: Connect services with N8N workflows

### Security & Operations
- **Single Sign-On**: Centralized authentication for all services
- **Password Management**: Self-hosted Bitwarden-compatible server
- **SSL Everywhere**: Automatic HTTPS with Let's Encrypt
- **Secure Networks**: Isolated overlay networks for service communication

### Utilities & Tools
- **Central Dashboard**: One-stop access to all your services
- **Developer Tools**: Base64, JWT, hash generators, and more
- **Push Notifications**: Mobile/desktop alerts from your services
- **Health Monitoring**: Visual status of all infrastructure components

## 🔍 Service Details

### Why These Services?

**Prometheus + Grafana + Loki**: The gold standard for monitoring. Prometheus collects metrics, Loki handles logs, Grafana visualizes everything. This combination provides complete observability.

**Traefik**: Modern reverse proxy that automatically discovers services and handles SSL. Perfect for container environments.

**Authelia + Vaultwarden**: Provides enterprise-grade security. Authelia handles SSO/2FA, Vaultwarden manages passwords securely.

**Woodpecker CI**: Lightweight, Docker-native CI/CD alternative to Jenkins. Perfect for container-based workflows.

**N8N**: Open-source alternative to Zapier. Automate workflows between your services without vendor lock-in.

## 🛠️ Management

### Daily Operations
- **View Logs**: Access via Grafana or `docker service logs lab-core_<service>`
- **Scale Services**: `docker service scale lab-core_<service>=<replicas>`
- **Update Services**: `docker service update --image <new-image> lab-core_<service>`

### Backup Strategy
- **Automated Backups**: `./scripts/backup.sh` backs up all persistent data
- **Volume Backup**: All service data stored in Docker volumes
- **Configuration Backup**: All configs in git repository

### Troubleshooting
- **Service Health**: Check Grafana dashboards or Portainer
- **Log Analysis**: Use Loki/Grafana for log searching
- **Network Issues**: Verify Docker networks and Traefik routing

## 🔐 Security Considerations

- All external traffic encrypted (HTTPS only)
- Internal service communication via encrypted overlay networks
- Secrets managed via Docker secrets or environment variables
- Database credentials isolated per service
- Regular security updates via container image updates

## 📈 Scaling

The stack is designed to scale:
- **Single Node**: Perfect for personal/development use
- **Multi-Node**: Scale compute across multiple servers
- **Service Scaling**: Individual services can be scaled independently
- **Storage**: Use external storage for production workloads

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Make changes
4. Test deployment
5. Submit pull request

## 📄 License

[Specify your license here]

## 🆘 Support

- Check service logs via Grafana or Docker
- Review configurations in `configs/` directory
- Consult `CREDENTIALS.md` for access information
- Check Docker Swarm status: `docker node ls`

---

**Lab-Core** transforms a single server into a complete development infrastructure platform. From monitoring to CI/CD, from security to utilities - everything you need to build, deploy, and manage modern applications.