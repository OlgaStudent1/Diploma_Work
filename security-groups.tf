# ============================================================
# SECURITY GROUPS — DIPLOMA PROJECT
# VPC: diploma
# Default Yandex security group is NOT managed or modified.
# ============================================================

# ------------------------------------------------------------
# BASTION — SSH entry point
# ------------------------------------------------------------

resource "yandex_vpc_security_group" "bastion" {
  name        = "diploma-bastion-sg"
  description = "SSH access to bastion from administrator"
  network_id  = yandex_vpc_network.diploma.id

  ingress {
    protocol       = "TCP"
    description    = "SSH from administrator"
    port           = 22
    v4_cidr_blocks = [var.admin_ip]
  }

  ingress {
    protocol       = "TCP"
    description    = "Zabbix passive agent checks"
    port           = 10050
    v4_cidr_blocks = ["10.20.31.3/32"]
  }

  egress {
    protocol       = "ANY"
    description    = "Outbound traffic"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# ------------------------------------------------------------
# WEB — web-d and web-e
# ------------------------------------------------------------

resource "yandex_vpc_security_group" "web" {
  name        = "diploma-web-sg"
  description = "Web servers access"
  network_id  = yandex_vpc_network.diploma.id

  ingress {
    protocol    = "TCP"
    description = "HTTP from future ALB subnets"
    port        = 80
    v4_cidr_blocks = [
      "10.20.3.0/24",
      "10.20.4.0/24",
      "10.20.5.0/24"
    ]
  }

  ingress {
    protocol          = "TCP"
    description       = "ALB health checks to web backends"
    port              = 80
    predefined_target = "loadbalancer_healthchecks"
  }

  ingress {
    protocol       = "TCP"
    description    = "SSH through bastion-a"
    port           = 22
    v4_cidr_blocks = ["10.20.4.27/32"]
  }

  ingress {
    protocol       = "TCP"
    description    = "Zabbix passive agent checks"
    port           = 10050
    v4_cidr_blocks = ["10.20.31.3/32"]
  }

  egress {
    protocol       = "ANY"
    description    = "Outbound traffic including Filebeat and updates"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# ------------------------------------------------------------
# ELASTICSEARCH — log storage
# ------------------------------------------------------------

resource "yandex_vpc_security_group" "elasticsearch" {
  name        = "diploma-elasticsearch-sg"
  description = "Elasticsearch internal access"
  network_id  = yandex_vpc_network.diploma.id

  ingress {
    protocol       = "TCP"
    description    = "SSH through bastion-a"
    port           = 22
    v4_cidr_blocks = ["10.20.4.27/32"]
  }

  ingress {
    protocol    = "TCP"
    description = "Filebeat from web-d and web-e"
    port        = 9200
    v4_cidr_blocks = [
      "10.20.5.17/32",
      "10.20.12.33/32"
    ]
  }

  ingress {
    protocol       = "TCP"
    description    = "Kibana connection"
    port           = 9200
    v4_cidr_blocks = ["10.20.32.18/32"]
  }

  ingress {
    protocol       = "TCP"
    description    = "Zabbix passive agent checks"
    port           = 10050
    v4_cidr_blocks = ["10.20.31.3/32"]
  }

  egress {
    protocol       = "ANY"
    description    = "Outbound traffic and updates"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# ------------------------------------------------------------
# ZABBIX — monitoring server
# ------------------------------------------------------------

resource "yandex_vpc_security_group" "zabbix" {
  name        = "diploma-zabbix-sg"
  description = "Zabbix server and frontend"
  network_id  = yandex_vpc_network.diploma.id

  ingress {
    protocol       = "TCP"
    description    = "SSH through bastion-a"
    port           = 22
    v4_cidr_blocks = ["10.20.4.27/32"]
  }

  ingress {
    protocol       = "TCP"
    description    = "Zabbix frontend through SSH tunnel"
    port           = 80
    v4_cidr_blocks = ["10.20.4.27/32"]
  }

  ingress {
    protocol    = "TCP"
    description = "Zabbix active agents"
    port        = 10051
    v4_cidr_blocks = [
      "10.20.4.27/32",
      "10.20.5.17/32",
      "10.20.12.33/32",
      "10.20.22.12/32",
      "10.20.32.18/32"
    ]
  }

  egress {
    protocol       = "ANY"
    description    = "Outbound traffic including agent checks"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# ------------------------------------------------------------
# KIBANA — log visualization
# ------------------------------------------------------------

resource "yandex_vpc_security_group" "kibana" {
  name        = "diploma-kibana-sg"
  description = "Kibana internal access"
  network_id  = yandex_vpc_network.diploma.id

  ingress {
    protocol       = "TCP"
    description    = "SSH through bastion-a"
    port           = 22
    v4_cidr_blocks = ["10.20.4.27/32"]
  }

  ingress {
    protocol       = "TCP"
    description    = "Kibana UI through SSH tunnel"
    port           = 5601
    v4_cidr_blocks = ["10.20.4.27/32"]
  }

  ingress {
    protocol       = "TCP"
    description    = "Zabbix passive agent checks"
    port           = 10050
    v4_cidr_blocks = ["10.20.31.3/32"]
  }

  egress {
    protocol       = "ANY"
    description    = "Outbound traffic and Elasticsearch connection"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# ------------------------------------------------------------
# ALB — future public HTTP load balancer
# ------------------------------------------------------------

resource "yandex_vpc_security_group" "alb" {
  name        = "diploma-alb-sg"
  description = "Public HTTP access and backend communication"
  network_id  = yandex_vpc_network.diploma.id

  ingress {
    protocol       = "TCP"
    description    = "Public HTTP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol       = "TCP"
    description    = "Public HTTPS"
    port           = 443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol          = "TCP"
    description       = "ALB health checks"
    port              = 30080
    predefined_target = "loadbalancer_healthchecks"
  }

  egress {
    protocol    = "ANY"
    description = "All traffic to web backends"
    from_port   = 0
    to_port     = 65535
    v4_cidr_blocks = [
      "10.20.5.17/32",
      "10.20.12.33/32"
    ]
  }
}
