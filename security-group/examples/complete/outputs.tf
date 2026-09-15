output "app_sg_id" {
  value = module.app_sg.security_group_id
}

output "db_sg_id" {
  value = module.db_sg.security_group_id
}
