# ============================================================
# LAUNCH TEMPLATE
# ============================================================
resource "aws_launch_template" "this" {
  name_prefix   = "${var.project}-${var.environment}-lt-"
  image_id      = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name

  iam_instance_profile {
    name = var.instance_profile_name
  }

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [var.webapp_sg_id]
  }

  user_data = base64encode(templatefile(var.user_data_path, {
    db_host                = var.db_host
    db_port                = var.db_port
    db_user                = var.db_user
    db_password_secret_arn = var.db_password_secret_arn
    db_name                = var.db_name
    app_port               = var.app_port
    s3_bucket_name         = var.s3_bucket_name
    sns_topic_arn          = var.sns_topic_arn
    aws_region             = var.aws_region

  }))

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name        = "${var.project}-${var.environment}-asg-instance"
      Environment = var.environment
    }
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size = 20
      volume_type = "gp3"
      encrypted   = true
      # kms_key_id  = var.ec2_kms_key_arn
    }
  }
}

# ============================================================
# AUTO SCALING GROUP
# ============================================================
resource "aws_autoscaling_group" "this" {
  name                      = "${var.project}-${var.environment}-asg"
  desired_capacity          = 3
  min_size                  = 3
  max_size                  = 5
  default_cooldown          = 60
  health_check_grace_period = 300   # Wait 5 minutes before marking instances unhealthy
  wait_for_capacity_timeout = "25m" # Wait up to 25 minutes for all instances to become healthy
  health_check_type         = "EC2"
  target_group_arns         = var.target_group_arn == null ? [] : [var.target_group_arn]

  launch_template {
    id      = aws_launch_template.this.id
    version = "$Latest"
  }
  vpc_zone_identifier = var.public_subnet_ids

  tag {
    key                 = "Name"
    value               = "${var.project}-${var.environment}-asg-instance"
    propagate_at_launch = true
  }
}

# ============================================================
# SCALING POLICIES
# ============================================================
resource "aws_autoscaling_policy" "scale_up" {
  name                   = "${var.project}-${var.environment}-scale-up"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 60
  autoscaling_group_name = aws_autoscaling_group.this.name
}

resource "aws_autoscaling_policy" "scale_down" {
  name                   = "${var.project}-${var.environment}-scale-down"
  scaling_adjustment     = -1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 60
  autoscaling_group_name = aws_autoscaling_group.this.name
}

# ============================================================
# CLOUDWATCH ALARMS
# ============================================================
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.project}-${var.environment}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 5
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  alarm_description   = "Scale up when average CPU > 5%"
  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.this.name
  }
  alarm_actions = [aws_autoscaling_policy.scale_up.arn]
}

resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "${var.project}-${var.environment}-cpu-low"
  comparison_operator = "LessThanThreshold"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 3
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  alarm_description   = "Scale down when average CPU < 3%"
  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.this.name
  }
  alarm_actions = [aws_autoscaling_policy.scale_down.arn]
}