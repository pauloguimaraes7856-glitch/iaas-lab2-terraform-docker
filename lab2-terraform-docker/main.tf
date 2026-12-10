locals {
  labels = {
    project    = var.project
    managed_by = "terraform"
  }

  app_name = "${var.project}-app"
  app_dir  = "${path.module}/../lab-ch4-docker/app"
  app_hash = sha1(join("", [for f in sort(fileset(local.app_dir, "**")) : filesha1("${local.app_dir}/${f}")]))
}

module "networks" {
  source = "./modules/networks"

  project         = var.project
  frontend_subnet = var.frontend_subnet
  backend_subnet  = var.backend_subnet
  labels          = local.labels
}

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "docker_volume" "pgdata" {
  name = "${var.project}-pgdata"

  dynamic "labels" {
    for_each = local.labels
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_image" "postgres" {
  name         = var.postgres_image
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = var.nginx_image
  keep_locally = true
}

resource "docker_image" "app" {
  name         = "${var.project}-app:1.0"
  keep_locally = true

  build {
    context = local.app_dir
    label   = local.labels
  }

  triggers = {
    source_hash = local.app_hash
  }
}

resource "docker_container" "db" {
  name    = "${var.project}-db"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=${var.db_name}",
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  networks_advanced {
    name    = module.networks.backend_name
    aliases = ["db"]
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U ${var.db_user} -d ${var.db_name}"]
    interval = "5s"
    timeout  = "3s"
    retries  = 10
  }

  dynamic "labels" {
    for_each = merge(local.labels, { role = "db" })
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_container" "app" {
  name    = local.app_name
  image   = docker_image.app.image_id
  restart = "unless-stopped"

  env = [
    "DB_HOST=db",
    "DB_NAME=${var.db_name}",
    "DB_USER=${var.db_user}",
    "DB_PASSWORD=${random_password.db.result}",
    "PORT=${var.app_port}",
  ]

  networks_advanced {
    name = module.networks.backend_name
  }

  networks_advanced {
    name = module.networks.frontend_name
  }

  dynamic "labels" {
    for_each = merge(local.labels, { role = "app" })
    content {
      label = labels.key
      value = labels.value
    }
  }

  depends_on = [docker_container.db]
}

resource "docker_container" "proxy" {
  name    = "${var.project}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = module.networks.frontend_name
  }

  ports {
    internal = 80
    external = var.proxy_port
    ip       = var.host_ip
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/proxy/default.conf.tftpl", {
      app_name = local.app_name
      app_port = var.app_port
    })
  }

  dynamic "labels" {
    for_each = merge(local.labels, { role = "proxy" })
    content {
      label = labels.key
      value = labels.value
    }
  }

  depends_on = [docker_container.app]
}
