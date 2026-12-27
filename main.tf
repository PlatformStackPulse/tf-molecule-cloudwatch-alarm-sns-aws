# -----------------------------------------------------
# Molecule: CloudWatch Alarm + SNS
# Composes a metric alarm with an SNS topic and optional
# email/Lambda subscriptions for alerting.
# -----------------------------------------------------

# --- SNS Topic for alarm notifications ---
module "topic" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-sns-topic-aws.git?ref=v1.1.0"

  context           = module.this.context
  kms_master_key_id = var.sns_kms_key_id
}

# --- SNS Subscriptions ---
module "subscriptions" {
  source   = "git::https://github.com/PlatformStackPulse/tf-atom-sns-topic-subscription-aws.git?ref=v1.1.0"
  for_each = { for idx, sub in var.subscriptions : idx => sub }

  context   = module.this.context
  topic_arn = module.topic.arn
  protocol  = each.value.protocol
  endpoint  = each.value.endpoint

  depends_on = [module.topic]
}

# --- CloudWatch Metric Alarm ---
module "alarm" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-cloudwatch-metric-alarm-aws.git?ref=v1.1.0"

  context             = module.this.context
  alarm_description   = var.alarm_description
  comparison_operator = var.comparison_operator
  evaluation_periods  = var.evaluation_periods
  metric_name         = var.metric_name
  metric_namespace    = var.metric_namespace
  period              = var.period
  statistic           = var.statistic
  threshold           = var.threshold
  treat_missing_data  = var.treat_missing_data
  dimensions          = var.dimensions

  alarm_actions             = [module.topic.arn]
  ok_actions                = var.notify_on_ok ? [module.topic.arn] : []
  insufficient_data_actions = []

  depends_on = [module.topic]
}
