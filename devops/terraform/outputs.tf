output "instance_id" {
  description = "EC2 instance ID of the Coffee Auction server."
  value       = aws_instance.app.id
}

output "public_ip" {
  description = "Public IPv4 address of the Coffee Auction server."
  value       = aws_instance.app.public_ip
}

output "website_url" {
  description = "HTTP URL of the Coffee Auction website."
  value       = "http://${aws_instance.app.public_ip}"
}

output "ssh_command" {
  description = "SSH command to connect to the server."
  value       = "ssh -i ${var.private_key_path} ubuntu@${aws_instance.app.public_ip}"
}

output "nagios_tunnel_command" {
  description = "SSH tunnel command to view the Nagios web UI privately at http://127.0.0.1:8080/nagios4/."
  value       = "ssh -i ${var.private_key_path} -N -L 8080:127.0.0.1:80 ubuntu@${aws_instance.app.public_ip}"
}

output "ansible_inventory_entry" {
  description = "Ready-to-paste host entry for devops/ansible/inventory.ini."
  value       = "app ansible_host=${aws_instance.app.public_ip} ansible_user=ubuntu ansible_ssh_private_key_file=${var.private_key_path}"
}
