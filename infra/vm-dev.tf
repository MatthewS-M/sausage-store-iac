# ВМ dev-контура. На неё Ansible ставит Docker и Vault (проект № 2), поэтому
# группа безопасности с портами 22 и 8200 назначена и ей.
resource "yandex_compute_instance" "vm_dev" {
  name        = "${var.project}-vm-dev"
  hostname    = "${var.project}-vm-dev"
  platform_id = "standard-v3"
  zone        = var.subnets["dev"].zone

  labels = merge(local.common_labels, { env = "dev" })

  resources {
    cores         = var.vm_resources["dev"].cores
    memory        = var.vm_resources["dev"].memory
    core_fraction = var.vm_resources["dev"].core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = var.vm_resources["dev"].disk_size
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.infra_subnet["dev"].id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.infra_sg.id]
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = {
    serial-port-enable = 0
    user-data          = local.cloud_init
  }
}
