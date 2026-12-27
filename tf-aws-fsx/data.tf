data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

data "aws_secretsmanager_secret_version" "ontap_fsx_admin" {
  count = var.ontap != null && try(var.ontap.fsx_admin_password_secret_id, null) != null ? 1 : 0

  secret_id = var.ontap.fsx_admin_password_secret_id
}

data "aws_secretsmanager_secret_version" "windows_self_managed_ad_password" {
  count = (
    var.windows != null &&
    try(var.windows.active_directory_id, null) == null &&
    try(var.windows.self_managed_ad, null) != null &&
    try(var.windows.self_managed_ad.password_secret_id, null) != null
  ) ? 1 : 0

  secret_id = var.windows.self_managed_ad.password_secret_id
}

data "aws_secretsmanager_secret_version" "ontap_svm_admin_password" {
  for_each = var.ontap != null ? {
    for svm_key, svm in var.ontap.svms : svm_key => svm
    if svm.svm_admin_password_secret_id != null
  } : {}

  secret_id = each.value.svm_admin_password_secret_id
}

data "aws_secretsmanager_secret_version" "ontap_active_directory_password" {
  for_each = var.ontap != null ? {
    for svm_key, svm in var.ontap.svms : svm_key => svm.active_directory
    if svm.active_directory != null && try(svm.active_directory.password_secret_id, null) != null
  } : {}

  secret_id = each.value.password_secret_id
}

data "aws_secretsmanager_secret_version" "snapmirror_source_admin_password" {
  count = (
    var.enable_ontap_snapmirror &&
    var.ontap_snapmirror != null &&
    try(var.ontap_snapmirror.source_admin_password_secret_id, null) != null
  ) ? 1 : 0

  secret_id = var.ontap_snapmirror.source_admin_password_secret_id
}

data "aws_secretsmanager_secret_version" "snapmirror_destination_admin_password" {
  count = (
    var.enable_ontap_snapmirror &&
    var.ontap_snapmirror != null &&
    try(var.ontap_snapmirror.destination_admin_password_secret_id, null) != null
  ) ? 1 : 0

  secret_id = var.ontap_snapmirror.destination_admin_password_secret_id
}
