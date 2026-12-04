data "yandex_compute_image" "ubuntu" {
  family = var.image_family
}

locals {
  common_labels = {
    project    = var.project
    managed-by = "terraform"
  }

  cloud_init = <<-EOT
    #cloud-config
    users:
      - name: ${var.vm_user}
        groups: sudo
        shell: /bin/bash
        sudo: "ALL=(ALL) NOPASSWD:ALL"
        ssh_authorized_keys:
          - ${var.ssh_public_key}
  EOT
}
