# Management account

locals {
  account_name = "management"
  app_id       = get_env("TENCENTCLOUD_APP_ID", "")
}
