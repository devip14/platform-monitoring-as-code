variable "cluster_id"     { type = string }
variable "cluster_name"   { type = string }
variable "sns_topic_arn"  { type = string }
variable "tags"           { type = map(string); default = {} }

resource "aws_cloudwatch_metric_alarm" "unhealthy_nodes" {
  alarm_name          = "${var.cluster_name}-unhealthy-nodes"
  alarm_description   = "EMR cluster has unhealthy nodes — investigate YARN and node health immediately"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "MRUnhealthyNodes"
  namespace           = "AWS/ElasticMapReduce"
  period              = 300
  statistic           = "Maximum"
  threshold           = 0
  treat_missing_data  = "notBreaching"
  alarm_actions       = [var.sns_topic_arn]
  ok_actions          = [var.sns_topic_arn]
  dimensions          = { JobFlowId = var.cluster_id }
  tags                = var.tags
}

resource "aws_cloudwatch_metric_alarm" "apps_failed" {
  alarm_name          = "${var.cluster_name}-apps-failed"
  alarm_description   = "More than 3 YARN apps failed in the last 15 minutes"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "AppsFailed"
  namespace           = "AWS/ElasticMapReduce"
  period              = 900
  statistic           = "Sum"
  threshold           = 3
  treat_missing_data  = "notBreaching"
  alarm_actions       = [var.sns_topic_arn]
  dimensions          = { JobFlowId = var.cluster_id }
  tags                = var.tags
}

resource "aws_cloudwatch_metric_alarm" "yarn_memory_low" {
  alarm_name          = "${var.cluster_name}-yarn-memory-low"
  alarm_description   = "YARN available memory below 15% — risk of job failures"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 3
  metric_name         = "YARNMemoryAvailablePercentage"
  namespace           = "AWS/ElasticMapReduce"
  period              = 300
  statistic           = "Average"
  threshold           = 15
  treat_missing_data  = "notBreaching"
  alarm_actions       = [var.sns_topic_arn]
  dimensions          = { JobFlowId = var.cluster_id }
  tags                = var.tags
}

resource "aws_cloudwatch_metric_alarm" "ec2_cpu_high" {
  alarm_name          = "${var.cluster_name}-cpu-high"
  alarm_description   = "EC2 CPU above 85% sustained for 15 minutes"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 85
  treat_missing_data  = "notBreaching"
  alarm_actions       = [var.sns_topic_arn]
  tags                = var.tags
}
