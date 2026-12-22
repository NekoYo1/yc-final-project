resource "yandex_container_registry" "app_registry" {
  name = "app-registry"
}

resource "yandex_container_repository" "app_repo" {
  name = "${yandex_container_registry.app_registry.id}/webapp"
}
