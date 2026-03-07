output "alb_dns_name"       { value = aws_lb.this.dns_name }
output "alb_sg_id"          { value = aws_security_group.alb.id }
output "core_tg_arn"        { value = aws_lb_target_group.core.arn }
output "view_tg_arn"        { value = aws_lb_target_group.view.arn }
output "listener_http_arn"  { value = aws_lb_listener.http.arn }