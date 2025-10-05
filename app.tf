# Internal Application Load Balancer (Internal ALB)
resource "aws_lb" "app" {
  name               = "${var.environment}-3tier-app-alb"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.app_sg.id]
  subnets            = aws_subnet.private[*].id

  enable_deletion_protection = false

  tags = {
    Name = "${var.environment}-3tier-app-alb"
  }
}

# App Target Group
resource "aws_lb_target_group" "app" {
  name     = "${var.environment}-3tier-app-tg"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200"
    path                = "/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    unhealthy_threshold = 2
  }

  tags = {
    Name = "${var.environment}-3tier-app-tg"
  }
}

# App Listener
resource "aws_lb_listener" "app" {
  load_balancer_arn = aws_lb.app.arn
  port              = "8080"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }

  tags = {
    Name = "${var.environment}-3tier-app-listener"
  }
}

# Launch Template for App Instances
resource "aws_launch_template" "app" {
  name_prefix   = "${var.environment}-3tier-app-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type

  vpc_security_group_ids = [aws_security_group.app_sg.id]

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y nodejs npm
    mkdir -p /opt/app
    cat > /opt/app/server.js << 'EOL'
const http = require('http');
const server = http.createServer((req, res) => {
  res.writeHead(200, { 'Content-Type': 'text/plain' });
  res.end('3-Tier App - App Tier Response');
});
server.listen(8080, () => console.log('App server running on port 8080'));
EOL
    cd /opt/app
    node server.js &
    EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.environment}-3tier-app-instance"
    }
  }
}

# Auto Scaling Group (ASG) for App
resource "aws_autoscaling_group" "app" {
  desired_capacity = 2
  max_size         = 4
  min_size         = 2

  health_check_grace_period = 300
  health_check_type         = "ELB"
  vpc_zone_identifier       = aws_subnet.private[*].id

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.app.arn]

  tag {
    key                 = "Name"
    value               = "${var.environment}-3tier-app-asg"
    propagate_at_launch = true
  }
}

# Scaling Policy for App (CPU-based scale out)
resource "aws_autoscaling_policy" "app_scale_out" {
  name                   = "${var.environment}-3tier-app-scale-out"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.app.name
}

# CloudWatch Alarm for App Scale Out
resource "aws_cloudwatch_metric_alarm" "app_high_cpu" {
  alarm_name          = "${var.environment}-3tier-app-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "120"
  statistic           = "Average"
  threshold           = 70
  alarm_description   = "This metric monitors app ec2 cpu utilization"
  alarm_actions       = [aws_autoscaling_policy.app_scale_out.arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.app.name
  }
}
