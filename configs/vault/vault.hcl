ui = true
disable_mlock = true

storage "file" {
  path = "/vault/data"
}

listener "tcp" {
  address     = "0.0.0.0:8200"
  tls_disable = "true"
}

telemetry {
  prometheus_retention_time = "30s"
  disable_hostname = true
}

api_addr = "http://vault:8200"
cluster_addr = "http://vault:8201"