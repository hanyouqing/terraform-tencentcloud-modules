locals {
  account_name = "personal"
  # Tencent Cloud APPID (used for COS bucket naming / remote state)
  app_id = get_env("TENCENTCLOUD_APP_ID", "REPLACE_ME")
}
