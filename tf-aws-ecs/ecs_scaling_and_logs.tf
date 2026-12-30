# ---------------------------------------------------------------------------
# Automatic scaling and log groups of the services.
# Both are empty by default: a caller that does not use them sees no change.
# ---------------------------------------------------------------------------
variable "autoscaling" {
  description = "Automatic scaling per service. Key = key of var.services, for example { web = { min = 2, max = 6, cpu = 65 } }."
  type = map(object({
    min                = number
    max                = number
    cpu                = optional(number, 65)
    memory             = optional(number, null)
    scale_in_cooldown  = optional(number, 300)
    scale_out_cooldown = optional(number, 60)
  }))
  default = {}

  validation {
    condition     = alltrue([for s in values(var.autoscaling) : s.min <= s.max])
    error_message = "min must not be above max."
  }
}

variable "log_groups" {
  description = "Log groups of the containers with the number of days to keep them, for example { web = { name = \"/ecs/shop/web\", retention_in_days = 90 } }."
  type = map(object({
    name              = string
    retention_in_days = optional(number, 90)
    kms_key_id        = optional(string, null)
  }))
  default = {}
}

resource "aws_cloudwatch_log_group" "services" {
  for_each = var.log_groups

  name              = each.value.name
  retention_in_days = each.value.retention_in_days
  kms_key_id        = each.value.kms_key_id

  tags = local.tags
}

resource "aws_appautoscaling_target" "services" {
  for_each = var.autoscaling

  service_namespace  = "ecs"
  scalable_dimension = "ecs:service:DesiredCount"
  resource_id        = "service/${aws_ecs_cluster.this.name}/${aws_ecs_service.this[each.key].name}"
  min_capacity       = each.value.min
  max_capacity       = each.value.max
}

resource "aws_appautoscaling_policy" "cpu" {
  for_each = var.autoscaling

  name               = "${local.name}-${each.key}-cpu"
  policy_type        = "TargetTrackingScaling"
  service_namespace  = aws_appautoscaling_target.services[each.key].service_namespace
  scalable_dimension = aws_appautoscaling_target.services[each.key].scalable_dimension
  resource_id        = aws_appautoscaling_target.services[each.key].resource_id

  target_tracking_scaling_policy_configuration {
    target_value       = each.value.cpu
    scale_in_cooldown  = each.value.scale_in_cooldown
    scale_out_cooldown = each.value.scale_out_cooldown

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
  }
}

resource "aws_appautoscaling_policy" "memory" {
  for_each = { for k, s in var.autoscaling : k => s if s.memory != null }

  name               = "${local.name}-${each.key}-memory"
  policy_type        = "TargetTrackingScaling"
  service_namespace  = aws_appautoscaling_target.services[each.key].service_namespace
  scalable_dimension = aws_appautoscaling_target.services[each.key].scalable_dimension
  resource_id        = aws_appautoscaling_target.services[each.key].resource_id

  target_tracking_scaling_policy_configuration {
    target_value       = each.value.memory
    scale_in_cooldown  = each.value.scale_in_cooldown
    scale_out_cooldown = each.value.scale_out_cooldown

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageMemoryUtilization"
    }
  }
}
