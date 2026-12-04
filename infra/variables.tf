variable "cloud_id" {
  description = "Yandex Cloud ID"
  type        = string
}

variable "folder_id" {
  description = "Yandex Cloud folder ID"
  type        = string
}

variable "zone" {
  description = "Default provider zone"
  type        = string
  default     = "ru-central1-a"
}

variable "project" {
  description = "Resource name prefix"
  type        = string
  default     = "sausage-store"
}

# dev and prod in different zones: the quota is 2 vCPU per zone
variable "subnets" {
  description = "Subnet zone and CIDR per environment"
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
  description = "VM image family"
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "vm_user" {
  description = "User created by cloud-init"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "SSH public key for the VMs (TF_VAR_ssh_public_key in CI)"
  type        = string
  sensitive   = true
}

variable "vm_resources" {
  description = "VM resources per environment"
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
  description = "Inbound TCP ports allowed by the security group"
  type        = map(number)
  default = {
    ssh   = 22
    vault = 8200
    # Vault for the k8s backend: cluster egress is limited to 80/443
    vault_k8s = 80
  }
}

variable "allowed_cidrs" {
  description = "Allowed source CIDRs for inbound traffic"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
