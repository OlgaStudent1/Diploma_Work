# NAT Gateway для выхода внутренних ВМ в интернет

resource "yandex_vpc_gateway" "diploma_nat" {
  name = "diploma-nat"

  shared_egress_gateway {}
}

# Таблица маршрутизации внутренних подсетей

resource "yandex_vpc_route_table" "private_rt" {
  name       = "diploma-private-rt"
  network_id = yandex_vpc_network.diploma.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.diploma_nat.id
  }
}
