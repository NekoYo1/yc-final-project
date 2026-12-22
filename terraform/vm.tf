resource "yandex_iam_service_account" "vm_sa" {
  name = "app-vm-sa"
}

resource "yandex_resourcemanager_folder_iam_member" "vm_sa_puller" {
  folder_id = var.yc_folder_id
  role      = "container-registry.images.puller"
  member    = "serviceAccount:${yandex_iam_service_account.vm_sa.id}"
}

resource "yandex_compute_instance" "app_vm" {
  name        = "app-vm"
  platform_id = "standard-v3"
  zone        = "ru-central1-a"

  resources {
    cores  = 2
    memory = 2
  }

  boot_disk {
    initialize_params {
      image_id = var.vm_image_id
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.app_subnet.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.app_sg.id]
  }

  service_account_id = yandex_iam_service_account.vm_sa.id

  metadata = {
    ssh-keys = "ubuntu:${file(pathexpand(var.ssh_public_key_path))}"
    user-data = templatefile("${path.module}/cloud-init.yaml", {
      registry_id    = yandex_container_registry.app_registry.id
      mysql_host     = yandex_mdb_mysql_cluster.app_mysql.host[0].fqdn
      mysql_password = var.mysql_password
    })
    serial-port-enable = "1"
    enable-oslogin     = "false"
  }

  depends_on = [yandex_resourcemanager_folder_iam_member.vm_sa_puller]
}

resource "terraform_data" "serial_console_auth" {
  triggers_replace = [yandex_compute_instance.app_vm.id]

  provisioner "local-exec" {
    command = "yc compute instance update ${yandex_compute_instance.app_vm.id} --serial-port-settings ssh-authorization=INSTANCE_METADATA"
  }
}
