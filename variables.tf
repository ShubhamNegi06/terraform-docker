variable "container_name" {
  type        = string
  default     = "nginx"
  description = "Name of the Docker container to be created"
}
variable "external_port" {
  type        = number
  default     = 8080
  description = "External port to map to the container's internal port"
}
variable "internal_port" {
  type        = number
  default     = 80
  description = "Internal port that the container will listen on"
}
