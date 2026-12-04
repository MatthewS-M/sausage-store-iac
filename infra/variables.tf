variable "cloud_id" {
  description = "ID облака в Yandex Cloud"
  type        = string
}

variable "folder_id" {
  description = "ID каталога в Yandex Cloud"
  type        = string
}

variable "zone" {
  description = "Зона по умолчанию для провайдера"
  type        = string
  default     = "ru-central1-a"
}

variable "project" {
  description = "Префикс имён ресурсов"
  type        = string
  default     = "sausage-store"
}

# dev и prod в разных зонах: квота нового облака — 2 vCPU на зону.
variable "subnets" {
  description = "Подсети по контурам: зона и CIDR"
  type = map(object({
    zone = string
    cidr = string
  }))
  default = {
    dev  = { zone = "ru-central1-a", cidr = "10.10.0.0/24" }
    prod = { zone = "ru-central1-d", cidr = "10.11.0.0/24" }
  }
}

variable "image_family" {
  description = "Семейство образа для ВМ"
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "vm_user" {
  description = "Пользователь, которого cloud-init создаёт на ВМ"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ для доступа к ВМ (в CI — TF_VAR_ssh_public_key)"
  type        = string
  sensitive   = true
}

variable "vm_resources" {
  description = "Ресурсы ВМ по контурам"
  type = map(object({
    cores         = number
    memory        = number
    core_fraction = number
    disk_size     = number
  }))
  default = {
    dev  = { cores = 2, memory = 2, core_fraction = 20, disk_size = 15 }
    prod = { cores = 2, memory = 2, core_fraction = 20, disk_size = 15 }
  }
}

variable "ingress_ports" {
  description = "Входящие TCP-порты, открытые в группе безопасности"
  type        = map(number)
  default = {
    ssh   = 22
    vault = 8200
    # Из учебного Kubernetes наружу открыты только 80 и 443: backend ходит в Vault через 80
    vault_k8s = 80
  }
}

variable "allowed_cidrs" {
  description = "Откуда разрешён входящий трафик на открытые порты"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
