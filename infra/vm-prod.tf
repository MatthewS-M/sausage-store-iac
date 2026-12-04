# ВМ prod-контура: входящий трафик ограничен группой безопасности (22 и 8200).
resource "yandex_compute_instance" "vm_prod" {
  name        = "${var.project}-vm-prod"
  hostname    = "${var.project}-vm-prod"
  platform_id = "standard-v3"
  zone        = var.subnets["prod"].zone

  labels = merge(local.common_labels, { env = "prod" })

  resources {
    cores         = var.vm_resources["prod"].cores
    memory        = var.vm_resources["prod"].memory
    core_fraction = var.vm_resources["prod"].core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = var.vm_resources["prod"].disk_size
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.infra_subnet["prod"].id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.infra_sg.id]
  }

  metadata = {
    serial-port-enable = 0
    user-data          = local.cloud_init
  }
}
