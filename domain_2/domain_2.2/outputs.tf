output "sqs_queue_url" {
  description = "The URL of the SQS queue for unseen domains."
  value       = aws_sqs_queue.dns_queue.id
}

output "dns_server_public_ip" {
  description = "The public IP address of the Unbound DNS server."
  value       = aws_eip.dns_server_ip.public_ip
}
