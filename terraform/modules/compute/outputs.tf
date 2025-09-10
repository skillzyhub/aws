output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.main.zone_id
}

output "internal_alb_dns_name" {
  description = "DNS name of the Internal Application Load Balancer"
  value       = aws_lb.internal.dns_name
}

output "frontend_instance_ids" {
  description = "IDs of frontend EC2 instances"
  value       = aws_autoscaling_group.frontend.id
}

output "backend_instance_ids" {
  description = "IDs of backend EC2 instances"
  value       = aws_autoscaling_group.backend.id
}

output "frontend_target_group_arn" {
  description = "ARN of the frontend target group"
  value       = aws_lb_target_group.frontend.arn
}

output "backend_target_group_arn" {
  description = "ARN of the backend target group"
  value       = aws_lb_target_group.backend.arn
}