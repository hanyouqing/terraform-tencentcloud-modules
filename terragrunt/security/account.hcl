# Security account placeholder — add units: cls, monitor, cos, kms, cam
locals {
  account_name = "security"
  app_id       = get_env("TENCENTCLOUD_SECURITY_APP_ID", get_env("TENCENTCLOUD_APP_ID", ""))
}
