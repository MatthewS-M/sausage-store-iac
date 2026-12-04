resource "yandex_vpc_network" "infra_network" {
  name = "${var.project}-network"
}

resource "yandex_vpc_subnet" "infra_subnet" {
  for_each = var.subnets

  name           = "${var.project}-subnet-${each.key}"
  zone           = each.value.zone
  network_id     = yandex_vpc_network.infra_network.id
  v4_cidr_blocks = [each.value.cidr]
}

# Весь исходящий трафик разрешён, входящий — только SSH (22) и HTTP Vault (8200).
resource "yandex_vpc_security_group" "infra_sg" {
  name        = "${var.project}-sg"
  description = "SSH и Vault снаружи, исходящий трафик без ограничений"
  network_id  = yandex_vpc_network.infra_network.id

  labels = local.common_labels

  dynamic "ingress" {
    for_each = var.ingress_ports
    content {
      description    = ingress.key
      protocol       = "TCP"
      port           = ingress.value
      v4_cidr_blocks = var.allowed_cidrs
    }
  }

  egress {
    description    = "any"
    protocol       = "ANY"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
