output "bookstore_api_url" {
  description = "Bookstore API URL"
  value       = "http://${module.bookstore.public_dns}/books"
}

output "bookstore_instance_public_ip" {
  description = "Public IP of the Bookstore EC2 instance"
  value       = module.bookstore.public_ip
}

output "bookstore_instance_id" {
  description = "EC2 instance ID of the Bookstore host"
  value       = module.bookstore.instance_id
}
