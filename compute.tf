
# Образ Ubuntu 22.04 LTS
locals {
  ubuntu_image_id = "fd85poejtcmddbfgkqkr"
  ssh_key         = "ubuntu:${file(pathexpand("~/.ssh/id_ed25519.pub"))}"
}

# ============================================================
# BASTION A
# ============================================================

resource "yandex_compute_instance" "bastion_a" {
  name        = "bastion-a"
  zone        = "ru-central1-a"
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    disk_id     = "fhmmd86lin0kak5kqprj"
    auto_delete = true
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.public_a.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.bastion.id]
  }

  lifecycle {
    ignore_changes = [metadata]
  }
}

# ============================================================
# WEB D — существующая ВМ bastion-d
# ============================================================

resource "yandex_compute_instance" "bastion_d" {
  name        = "bastion-d"
  zone        = "ru-central1-d"
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    disk_id     = "fv469bpmukjjj4ojdaru"
    auto_delete = true
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.public_d.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.web.id]
  }

  lifecycle {
    ignore_changes = [metadata]
  }
}

# ============================================================
# WEB E — веб-сервер в зоне E
# ============================================================

resource "yandex_compute_instance" "web_e" {
  name        = "web-e"
  hostname    = "web-e"
  zone        = "ru-central1-e"
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = local.ubuntu_image_id
      size     = 10
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.web_e.id
    nat                = false
    security_group_ids = [yandex_vpc_security_group.web.id]
  }

  metadata = {
    ssh-keys = local.ssh_key
  }
}

# ============================================================
# ELASTICSEARCH DATA — дополнительный SSD 20 ГБ
# ============================================================

resource "yandex_compute_disk" "elasticsearch_data" {
  name        = "elasticsearch-data"
  description = "SSD for Elasticsearch data"
  type        = "network-ssd"
  zone        = "ru-central1-e"
  size        = 20
}

# ============================================================
# ELASTICSEARCH — сбор и хранение логов, зона E
# ============================================================

resource "yandex_compute_instance" "elasticsearch" {
  name                      = "elasticsearch"
  hostname                  = "elasticsearch"
  zone                      = "ru-central1-e"
  platform_id               = "standard-v3"
  allow_stopping_for_update = true

  resources {
    cores         = 2
    memory        = 4
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = local.ubuntu_image_id
      size     = 10
      type     = "network-hdd"
    }
  }

  secondary_disk {
    disk_id     = yandex_compute_disk.elasticsearch_data.id
    device_name = "elasticsearch-data"
    auto_delete = false
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.data_e.id
    nat                = false
    security_group_ids = [yandex_vpc_security_group.elasticsearch.id]
  }

  metadata = {
    ssh-keys = local.ssh_key
  }
}

# ============================================================
# ZABBIX — мониторинг, зона A
# ============================================================

resource "yandex_compute_instance" "zabbix" {
  name        = "zabbix"
  hostname    = "zabbix"
  zone        = "ru-central1-a"
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 4
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = local.ubuntu_image_id
      size     = 10
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.management_a.id
    nat                = false
    security_group_ids = [yandex_vpc_security_group.zabbix.id]
  }

  metadata = {
    ssh-keys = local.ssh_key
  }
}

# ============================================================
# KIBANA — визуализация логов, зона D
# ============================================================

resource "yandex_compute_instance" "kibana" {
  name        = "kibana"
  hostname    = "kibana"
  zone        = "ru-central1-d"
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = local.ubuntu_image_id
      size     = 10
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.management_d.id
    nat                = false
    security_group_ids = [yandex_vpc_security_group.kibana.id]
  }

  metadata = {
    ssh-keys = local.ssh_key
  }
}

