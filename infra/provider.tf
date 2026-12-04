# ==================================
# Terraform & Provider Configuration
# ==================================

terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.130"
    }
  }
  required_version = ">= 1.5"

  # State хранится в GitLab (Terraform states). Адреса в CI задаются переменными
  # TF_HTTP_ADDRESS / TF_HTTP_LOCK_ADDRESS / TF_HTTP_UNLOCK_ADDRESS,
  # логин и пароль — TF_HTTP_USERNAME / TF_HTTP_PASSWORD (в CI это gitlab-ci-token и CI_JOB_TOKEN).
  backend "http" {
    lock_method    = "POST"
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
}

provider "yandex" {
  service_account_key_file = "authorized_key.json"
  cloud_id                 = var.cloud_id
  folder_id                = var.folder_id
  zone                     = var.zone
}
