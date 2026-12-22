resource "yandex_vpc_network" "app_net" {
  name = "app-network"
}

resource "yandex_vpc_subnet" "app_subnet" {
  name           = "app-subnet"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.app_net.id
  v4_cidr_blocks = ["10.10.0.0/24"]
}

resource "yandex_vpc_security_group" "app_sg" {
  name        = "app-security-group"
  description = "Allow SSH, HTTP, HTTPS"
  network_id  = yandex_vpc_network.app_net.id

  ingress {
    protocol       = "TCP"
    description    = "SSH"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 22
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 80
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTPS"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 443
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "mysql_sg" {
  name        = "mysql-security-group"
  description = "Allow MySQL from app subnet"
  network_id  = yandex_vpc_network.app_net.id

  ingress {
    protocol       = "TCP"
    description    = "MySQL from app subnet"
    v4_cidr_blocks = ["10.10.0.0/24"]
    port           = 3306
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
