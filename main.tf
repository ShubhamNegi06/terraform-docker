terraform {
  required_providers {
    docker = {
        source = "kreuzwerker/docker"
        version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "tcp://192.168.1.100:2375/"
}

#Pull the latest nginx image
resource "docker_image" "nginx" {
  name         = "nginx:latest"
  keep_locally = false
}

#Create a container from the nginx image
resource "docker_container" "web" {
    name  = var.container_name
    image = docker_image.nginx.image_id
    
    ports {
        internal = 80
        external = 8080
    }
}