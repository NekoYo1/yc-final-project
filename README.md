# Итоговый проект: Веб-приложение в Yandex Cloud (Terraform + Docker)

## Описание проекта

Проект представляет собой полный цикл развертывания простого веб-приложения (Python/Flask) в облачной инфраструктуре Yandex Cloud с использованием принципов IaC (Infrastructure as Code).

### Архитектура

- **VPC и подсеть (`app-network`, `app-subnet`, `10.10.0.0/24`)** в зоне `ru-central1-a`.
- **Группы безопасности**:
  - `app-security-group`: входящий трафик на порты `22` (SSH), `80` (HTTP), `443` (HTTPS).
  - `mysql-security-group`: доступ к MySQL (`3306`) только из подсети приложения.
- **Виртуальная машина (`app-vm`, Ubuntu 22.04)**:
  - Публичный IPv4-адрес: `89.169.157.122`.
  - Сервисный аккаунт `app-vm-sa` с ролью `container-registry.images.puller`.
  - Установка Docker и Docker Compose через `user-data` (cloud-init).
- **Управляемая БД (`app-mysql-cluster`, MySQL 8.0)**:
  - База данных: `appdb`, пользователь: `appuser`.
  - FQDN хоста: `rc1a-sp7rvq40nfl8efis.mdb.yandexcloud.net`.
  - SSL-сертификат Yandex Cloud (`root.crt`) встроен в образ.
- **Container Registry**:
  - Реестр `app-registry` (`crpkcsmbp3rae93sgq8g`), репозиторий `webapp`.
  - Образ: `cr.yandex/crpkcsmbp3rae93sgq8g/webapp:latest` (multi-stage build).
- **Удалённое состояние Terraform**:
  - State-файл в Object Storage (бакет `my-terraform-state-2024`).
  - Statelocking через YDB (`tf-locks-db`, таблица `terraform-locks`).

## Структура репозитория

```text
yc-final-project/
├── app/
│   ├── app.py
│   ├── Dockerfile
│   ├── requirements.txt
│   └── root.crt
├── deploy/
│   ├── .env.example
│   └── docker-compose.yml
├── terraform/
│   ├── backend.tf
│   ├── cloud-init.yaml
│   ├── mysql.tf
│   ├── network.tf
│   ├── outputs.tf
│   ├── providers.tf
│   ├── registry.tf
│   ├── terraform.tfvars      # не коммитится (в .gitignore)
│   ├── variables.tf
│   ├── versions.tf
│   └── vm.tf
├── .gitignore
└── README.md
```

## Скриншоты

### 1. Виртуальная машина в Yandex Cloud
![VM Overview](https://raw.githubusercontent.com/NekoYo1/yc-final-project/main/img/01-vm.png)

### 2. Образ в Container Registry
![Container Registry](https://raw.githubusercontent.com/NekoYo1/yc-final-project/main/img/02-registry.png)

### 3. Управляемая БД MySQL
![MySQL Cluster](https://raw.githubusercontent.com/NekoYo1/yc-final-project/main/img/03-mysql.png)

### 4. Удалённый Terraform state в Object Storage
![S3 State](https://raw.githubusercontent.com/NekoYo1/yc-final-project/main/img/04-s3-state.png)

### 5. Таблица блокировок в YDB (statelocking)
![YDB Locks](https://raw.githubusercontent.com/NekoYo1/yc-final-project/main/img/05-ydb-locks.png)

### 6. Работающее приложение (ответ по IP)
![Curl Output](https://raw.githubusercontent.com/NekoYo1/yc-final-project/main/img/06-curl-working.png)
