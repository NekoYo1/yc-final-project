output "vm_public_ip" {
  value = yandex_compute_instance.app_vm.network_interface[0].nat_ip_address
}

output "mysql_host" {
  value = yandex_mdb_mysql_cluster.app_mysql.host[0].fqdn
}

output "registry_id" {
  value = yandex_container_registry.app_registry.id
}

output "repository_name" {
  value = yandex_container_repository.app_repo.name
}
