locals {
  default_tags = merge(
    {
      ManagedBy   = "terraform"
      Module      = "github.com/hanyouqing/terraform-tencentcloud-modules/vpc"
      Project     = var.project
      Environment = var.environment
    },
    var.tags
  )
}

resource "tencentcloud_vpc" "this" {
  name            = var.vpc_name
  cidr_block      = var.cidr_block
  dns_servers     = var.dns_servers
  is_multicast    = var.is_multicast
  assistant_cidrs = var.assistant_cidrs

  tags = local.default_tags
}

resource "tencentcloud_route_table" "public" {
  for_each = var.public_subnets

  vpc_id = tencentcloud_vpc.this.id
  name   = "${each.value.name}-rt"

  tags = merge(local.default_tags, { Tier = "public" })
}

resource "tencentcloud_route_table" "private" {
  for_each = var.private_subnets

  vpc_id = tencentcloud_vpc.this.id
  name   = "${each.value.name}-rt"

  tags = merge(local.default_tags, { Tier = "private" })
}

resource "tencentcloud_subnet" "public" {
  for_each = var.public_subnets

  vpc_id            = tencentcloud_vpc.this.id
  name              = each.value.name
  cidr_block        = each.value.cidr_block
  availability_zone = each.value.availability_zone
  is_multicast      = each.value.is_multicast
  route_table_id    = tencentcloud_route_table.public[each.key].id

  tags = merge(local.default_tags, { Tier = "public" })
}

resource "tencentcloud_subnet" "private" {
  for_each = var.private_subnets

  vpc_id            = tencentcloud_vpc.this.id
  name              = each.value.name
  cidr_block        = each.value.cidr_block
  availability_zone = each.value.availability_zone
  is_multicast      = each.value.is_multicast
  route_table_id    = tencentcloud_route_table.private[each.key].id

  tags = merge(local.default_tags, { Tier = "private" })
}

resource "tencentcloud_eip" "nat" {
  count = var.create_nat_gateway ? var.nat_eip_count : 0

  name = "${var.nat_gateway_name}-eip-${count.index + 1}"
  type = "EIP"

  tags = local.default_tags
}

resource "tencentcloud_nat_gateway" "this" {
  count = var.create_nat_gateway ? 1 : 0

  name                = var.nat_gateway_name
  vpc_id              = tencentcloud_vpc.this.id
  nat_product_version = var.nat_product_version
  bandwidth           = var.nat_product_version == 1 ? var.nat_bandwidth : null
  max_concurrent      = var.nat_product_version == 1 ? var.nat_max_concurrent : null
  assigned_eip_set    = [for e in tencentcloud_eip.nat : e.public_ip]
  subnet_id           = var.nat_subnet_key != "" ? tencentcloud_subnet.private[var.nat_subnet_key].id : null

  tags = local.default_tags
}

resource "tencentcloud_route_table_entry" "private_default_nat" {
  for_each = var.create_nat_gateway ? var.private_subnets : {}

  route_table_id         = tencentcloud_route_table.private[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  next_type              = "NAT"
  next_hub               = tencentcloud_nat_gateway.this[0].id
  description            = "Default route via NAT gateway"
}
