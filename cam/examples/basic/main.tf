module "cam" {
  source = "../.."

  roles = {
    cvm-cos-readonly = {
      description = "CVM assume role with COS read-only"
      document = jsonencode({
        version = "2.0"
        statement = [{
          effect    = "allow"
          principal = { service = ["cvm.qcloud.com"] }
          action    = ["name/sts:AssumeRole"]
        }]
      })
      policy_names = ["QcloudCOSReadonlyAccess"]
    }
  }

  project     = "examples"
  environment = "basic"
}
