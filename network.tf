resource "yandex_vpc_network" "diploma" {
  name        = "diploma-vpc"
  description = "Network for diploma project"
}

# ============================================================
# СУЩЕСТВУЮЩИЕ ПУБЛИЧНЫЕ ПОДСЕТИ 
# ============================================================

resource "yandex_vpc_subnet" "public_a" {
  name           = "diploma-public-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.diploma.id
  v4_cidr_blocks = ["10.20.4.0/24"]
}

resource "yandex_vpc_subnet" "public_e" {
  name           = "diploma-public-e"
  zone           = "ru-central1-e"
  network_id     = yandex_vpc_network.diploma.id
  v4_cidr_blocks = ["10.20.3.0/24"]
}

resource "yandex_vpc_subnet" "public_d" {
  name           = "diploma-public-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.diploma.id
  v4_cidr_blocks = ["10.20.5.0/24"]
}

# ============================================================
# РЕЗЕРВНАЯ ПОДСЕТЬ ВЕБ-СЕРВЕРА — ПОКА БЕЗ NAT
# ============================================================

resource "yandex_vpc_subnet" "web_a" {
  name           = "diploma-web-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.diploma.id
  v4_cidr_blocks = ["10.20.11.0/24"]
}

# ============================================================
# ПОДСЕТЬ ВЕБ-СЕРВЕРА E — С NAT
# ============================================================

resource "yandex_vpc_subnet" "web_e" {
  name           = "diploma-web-e"
  zone           = "ru-central1-e"
  network_id     = yandex_vpc_network.diploma.id
  v4_cidr_blocks = ["10.20.12.0/24"]
  route_table_id = yandex_vpc_route_table.private_rt.id
}

# ============================================================
# ПОДСЕТЬ ELASTICSEARCH — С NAT
# ============================================================

resource "yandex_vpc_subnet" "data_e" {
  name           = "diploma-data-e"
  zone           = "ru-central1-e"
  network_id     = yandex_vpc_network.diploma.id
  v4_cidr_blocks = ["10.20.22.0/24"]
  route_table_id = yandex_vpc_route_table.private_rt.id
}

# ============================================================
# ПОДСЕТЬ ZABBIX — С NAT
# ============================================================

resource "yandex_vpc_subnet" "management_a" {
  name           = "diploma-management-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.diploma.id
  v4_cidr_blocks = ["10.20.31.0/24"]
  route_table_id = yandex_vpc_route_table.private_rt.id
}

# ============================================================
# ПОДСЕТЬ KIBANA — С NAT
# ============================================================

resource "yandex_vpc_subnet" "management_d" {
  name           = "diploma-management-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.diploma.id
  v4_cidr_blocks = ["10.20.32.0/24"]
  route_table_id = yandex_vpc_route_table.private_rt.id
}
