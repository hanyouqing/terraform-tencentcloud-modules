locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/clb"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_clb_instance" "this" {
  network_type               = var.network_type
  clb_name                   = var.clb_name
  project_id                 = var.project_id
  vpc_id                     = var.vpc_id
  subnet_id                  = var.network_type == "INTERNAL" ? var.subnet_id : null
  security_groups            = length(var.security_groups) > 0 ? var.security_groups : null
  internet_bandwidth_max_out = var.network_type == "OPEN" ? var.internet_bandwidth_max_out : null
  internet_charge_type       = var.network_type == "OPEN" ? var.internet_charge_type : null
  sla_type                   = var.sla_type
  tags                       = local.default_tags

  lifecycle {
    precondition {
      condition     = var.network_type != "INTERNAL" || var.subnet_id != null
      error_message = "subnet_id is required when network_type is INTERNAL."
    }
  }
}

resource "tencentcloud_clb_listener" "this" {
  for_each = var.listeners

  clb_id                     = tencentcloud_clb_instance.this.id
  listener_name              = coalesce(each.value.listener_name, each.key)
  protocol                   = each.value.protocol
  port                       = each.value.port
  scheduler                  = each.value.scheduler
  session_expire_time        = each.value.session_expire_time
  health_check_switch        = each.value.health_check
  health_check_type          = each.value.health_check_type
  health_check_port          = each.value.health_check_port
  health_check_interval_time = each.value.health_check_interval
  health_check_health_num    = each.value.health_check_health_num
  health_check_unhealth_num  = each.value.health_check_unhealth_num
  certificate_ssl_mode       = each.value.certificate_id != null ? "UNIDIRECTIONAL" : null
  certificate_id             = each.value.certificate_id
  sni_switch                 = each.value.sni_switch
}

resource "tencentcloud_clb_attachment" "this" {
  for_each = var.targets

  clb_id      = tencentcloud_clb_instance.this.id
  listener_id = tencentcloud_clb_listener.this[each.value.listener_key].listener_id

  targets {
    instance_id = each.value.instance_id
    eni_ip      = each.value.eni_ip
    port        = each.value.port
    weight      = each.value.weight
  }
}
