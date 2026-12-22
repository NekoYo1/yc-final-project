resource "yandex_mdb_mysql_cluster" "app_mysql" {
  name               = "app-mysql-cluster"
  environment        = "PRESTABLE"
  network_id         = yandex_vpc_network.app_net.id
  version            = "8.0"
  security_group_ids = [yandex_vpc_security_group.mysql_sg.id]

  resources {
    resource_preset_id = "b1.medium"
    disk_type_id       = "network-ssd"
    disk_size          = 10
  }

  host {
    zone      = "ru-central1-a"
    subnet_id = yandex_vpc_subnet.app_subnet.id
  }
}

resource "yandex_mdb_mysql_database" "app_db" {
  cluster_id = yandex_mdb_mysql_cluster.app_mysql.id
  name       = "appdb"
}

resource "yandex_mdb_mysql_user" "app_user" {
  cluster_id = yandex_mdb_mysql_cluster.app_mysql.id
  name       = "appuser"
  password   = var.mysql_password

  permission {
    database_name = yandex_mdb_mysql_database.app_db.name
    roles         = ["ALL"]
  }
}
