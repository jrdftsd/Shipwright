output "repository_url" {
  description = "Where images are pushed to"
  value       = aws_ecr_repository.api.repository_url
}

output "server_id" {
  description = "The server's ID, used by SSM"
  value       = aws_instance.server.id
}

output "server_public_ip" {
  description = "The server's public address. It changes each session"
  value       = aws_instance.server.public_ip
}
