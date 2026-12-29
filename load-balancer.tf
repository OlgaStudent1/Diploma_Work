
# ============================================================
# TARGET GROUP — два веб-сервера в зонах D и E
# ============================================================

resource "yandex_alb_target_group" "diploma_web" {
  name = "diploma-web-targets"

  target {
    subnet_id  = yandex_vpc_subnet.public_d.id
    ip_address = yandex_compute_instance.bastion_d.network_interface[0].ip_address
  }

  target {
    subnet_id  = yandex_vpc_subnet.web_e.id
    ip_address = yandex_compute_instance.web_e.network_interface[0].ip_address
  }
}

# ============================================================
# BACKEND GROUP — HTTP на порту 80
# ============================================================

resource "yandex_alb_backend_group" "diploma_web" {
  name = "diploma-web-backend"

  http_backend {
    name             = "web-backend"
    weight           = 1
    port             = 80
    target_group_ids = [yandex_alb_target_group.diploma_web.id]

    healthcheck {
      timeout          = "1s"
      interval         = "2s"
      healthcheck_port = 80

      http_healthcheck {
        path = "/"
      }
    }
  }
}

# ============================================================
# HTTP ROUTER
# ============================================================

resource "yandex_alb_http_router" "diploma" {
  name = "diploma-web-router"
}

# ============================================================
# VIRTUAL HOST
# ============================================================

resource "yandex_alb_virtual_host" "diploma" {
  name           = "diploma-web-host"
  http_router_id = yandex_alb_http_router.diploma.id

  route {
    name = "web-route"

    http_route {
      http_route_action {
        backend_group_id = yandex_alb_backend_group.diploma_web.id
        timeout          = "3s"
      }
    }
  }
}

# ============================================================
# APPLICATION LOAD BALANCER — зоны D и E
# ============================================================

resource "yandex_alb_load_balancer" "diploma" {
  name               = "diploma-web-alb"
  network_id         = yandex_vpc_network.diploma.id
  security_group_ids = [yandex_vpc_security_group.alb.id]

  allocation_policy {
    location {
      zone_id   = "ru-central1-d"
      subnet_id = yandex_vpc_subnet.public_d.id
    }

    location {
      zone_id   = "ru-central1-e"
      subnet_id = yandex_vpc_subnet.public_e.id
    }
  }

  # HTTP listener — порт 80
  listener {
    name = "http-listener"

    endpoint {
      address {
        external_ipv4_address {
          address = "51.250.74.122"
        }
      }

      ports = [80]
    }

    http {
      handler {
        http_router_id = yandex_alb_http_router.diploma.id
      }
    }
  }

  # HTTPS listener — порт 443
  listener {
    name = "https-listener"

    endpoint {
      address {
        external_ipv4_address {
          address = "51.250.74.122"
        }
      }

      ports = [443]
    }

    tls {
      default_handler {
        http_handler {
          http_router_id = yandex_alb_http_router.diploma.id
        }

        certificate_ids = ["fpqsu73vs03euvspat63"]
      }
    }
  }
}

