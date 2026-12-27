# ===========================================================================
# Repositories, lifecycle policy and repository policy are defined in
# repositories.tf, lifecycle_policies.tf, registry_policies.tf, locals.tf and
# data.tf.
# ===========================================================================

# ===========================================================================
# REPLICATION CONFIGURATION (registry-level)
# ===========================================================================
resource "aws_ecr_replication_configuration" "this" {
  count = var.enable_replication ? 1 : 0

  replication_configuration {
    rule {
      dynamic "destination" {
        for_each = var.replication_destinations
        content {
          region      = destination.value.region
          registry_id = destination.value.registry_id
        }
      }

      dynamic "repository_filter" {
        for_each = var.replication_repository_filters
        content {
          filter      = repository_filter.value
          filter_type = "PREFIX_MATCH"
        }
      }
    }
  }
}

# ===========================================================================
# PULL-THROUGH CACHE RULES
# ===========================================================================
resource "aws_ecr_pull_through_cache_rule" "this" {
  for_each = var.pull_through_cache_rules

  ecr_repository_prefix = each.key
  upstream_registry_url = each.value.upstream_registry_url
  credential_arn        = each.value.credential_arn
}
