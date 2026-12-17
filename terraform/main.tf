resource "random_password" "db_password" {
  length  = 16
  special = false
}

resource "random_password" "jwt_secret" {
  length  = 32
  special = false
}

resource "docker_network" "tf_net" {
  name   = "${var.project_name}-net"
  driver = "bridge"

  labels {
    label = "project"
    value = var.project_name
  }
}

resource "docker_volume" "tf_pgdata" {
  name = "${var.project_name}-pgdata"

  labels {
    label = "project"
    value = var.project_name
  }
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "redis" {
  name         = "redis:7-alpine"
  keep_locally = true
}

resource "docker_container" "postgres" {
  name    = "${var.project_name}-postgres"
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=taskflow",
    "POSTGRES_USER=taskflow_user",
    "POSTGRES_PASSWORD=${random_password.db_password.result}",
  ]

  mounts {
    target    = "/var/lib/postgresql/data"
    source    = docker_volume.tf_pgdata.name
    type      = "volume"
    read_only = false
  }

  upload {
    file    = "/docker-entrypoint-initdb.d/init.sql"
    content = file("${path.module}/../backend/db/init.sql")
  }

  networks_advanced {
    name    = docker_network.tf_net.name
    aliases = ["postgres"]
  }

  labels {
    label = "project"
    value = var.project_name
  }

  labels {
    label = "tier"
    value = "database"
  }
}

resource "docker_container" "redis" {
  name    = "${var.project_name}-redis"
  image   = docker_image.redis.image_id
  restart = "unless-stopped"

  networks_advanced {
    name    = docker_network.tf_net.name
    aliases = ["redis"]
  }

  labels {
    label = "project"
    value = var.project_name
  }

  labels {
    label = "tier"
    value = "cache"
  }
}

resource "docker_container" "backend" {
  name    = "${var.project_name}-backend"
  image   = var.backend_image
  restart = "unless-stopped"

  env = [
    "PORT=3002",
    "DATABASE_URL=postgresql://taskflow_user:${random_password.db_password.result}@postgres:5432/taskflow",
    "REDIS_URL=redis://redis:6379",
    "JWT_SECRET=${random_password.jwt_secret.result}",
  ]

  networks_advanced {
    name    = docker_network.tf_net.name
    aliases = ["backend"]
  }

  depends_on = [
    docker_container.postgres,
    docker_container.redis,
  ]

  labels {
    label = "project"
    value = var.project_name
  }

  labels {
    label = "tier"
    value = "backend"
  }

  labels {
    label = "environment"
    value = var.environment
  }
}

resource "docker_container" "frontend" {
  name    = "${var.project_name}-frontend"
  image   = var.frontend_image
  restart = "unless-stopped"

  ports {
    internal = 80
    external = var.frontend_host_port
  }

  networks_advanced {
    name = docker_network.tf_net.name
  }

  depends_on = [
    docker_container.backend,
  ]

  labels {
    label = "project"
    value = var.project_name
  }

  labels {
    label = "tier"
    value = "frontend"
  }

  labels {
    label = "environment"
    value = var.environment
  }
}
