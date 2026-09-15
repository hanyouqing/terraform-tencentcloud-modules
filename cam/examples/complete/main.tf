module "cam" {
  source = "../.."

  custom_policies = {
    app-cos-limited = {
      description = "Limited COS access for app"
      document = jsonencode({
        version = "2.0"
        statement = [{
          effect   = "allow"
          action   = ["cos:GetObject", "cos:PutObject"]
          resource = ["qcs::cos:*:*:tf-example-*"]
        }]
      })
    }
  }

  roles = {
    app-runtime = {
      description = "Application runtime role"
      document = jsonencode({
        version = "2.0"
        statement = [{
          effect    = "allow"
          principal = { service = ["cvm.qcloud.com"] }
          action    = ["name/sts:AssumeRole"]
        }]
      })
      custom_policy_keys = ["app-cos-limited"]
    }
  }

  groups = {
    developers = {
      remark       = "Application developers"
      policy_names = ["QcloudCOSReadonlyAccess"]
    }
  }

  # Wire real IdP metadata via TF_VAR_saml_metadata_base64 when applying
  saml_providers = length(var.saml_metadata_base64) > 0 ? {
    enterprise-idp = {
      description = "Enterprise SAML IdP"
      meta_data   = var.saml_metadata_base64
    }
  } : {}

  project     = "examples"
  environment = "complete"
}
