module "clb" {
  source = "../.."

  clb_name        = "complete-internal-clb"
  network_type    = "INTERNAL"
  vpc_id          = var.vpc_id
  subnet_id       = var.subnet_id
  security_groups = var.security_groups
  project         = "examples"
  environment     = "complete"

  listeners = {
    http = {
      protocol            = "HTTP"
      port                = 80
      scheduler           = "WRR"
      session_expire_time = 30
      health_check        = true
    }
  }

  targets = var.backend_instance_id == null ? {} : {
    app = {
      listener_key = "http"
      instance_id  = var.backend_instance_id
      port         = 8080
      weight       = 10
    }
  }
}
