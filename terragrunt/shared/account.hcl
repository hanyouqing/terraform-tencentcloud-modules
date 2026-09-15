# Shared services account placeholder — add units: vpc, dns, tcr, ccn
locals {
  account_name = "shared"
  app_id       = get_env("TENCENTCLOUD_SHARED_APP_ID", get_env("TENCENTCLOUD_APP_ID", ""))
}
