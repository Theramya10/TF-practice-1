module "acr" {
  source = "../../module/acr"
  acr    = {}
}

module "aks" {
  source = "../../module/aks"
  aks    = {}
}

module "application_gateway" {
  source              = "../../module/application_gateway"
  application_gateway = {}
}

module "bastion" {
  source  = "../../module/bastion"
  bastion = {}
}

module "diagnostic_settings" {
  source              = "../../module/diagnostic_settings"
  diagnostic_settings = {}
}

module "firewall" {
  source   = "../../module/firewall"
  firewall = {}
}

module "firewall_policy" {
  source                 = "../../module/firewall_policy"
  firewall_policies      = {}
  rule_collection_groups = {}
}

module "identity" {
  source   = "../../module/identity"
  identity = {}
}

module "keyvault" {
  source   = "../../module/keyvault"
  keyvault = {}
}

module "load_balancer" {
  source        = "../../module/load_balancer"
  load_balancer = {}
}

module "log_analytics" {
  source        = "../../module/log_analytics"
  log_analytics = {}
}

module "nic" {
  source = "../../module/nic"
  nic    = {}
}

module "nsg" {
  source = "../../module/nsg"
  nsg    = {}
}

module "peering" {
  source       = "../../module/peering"
  vnet_peering = {}
}

module "private_dns_zone" {
  source            = "../../module/private_dns_zone"
  private_dns_zones = {}
}

module "private_endpoint" {
  source            = "../../module/private_endpoint"
  private_endpoints = {}
}

module "public_ip" {
  source    = "../../module/public_ip"
  public_ip = {}
}

module "resource_group" {
  source         = "../../module/resource_group"
  resource_group = {}
}

module "rg" {
  source = "../../module/rg"
  rg     = {}
}

module "role_assignment" {
  source           = "../../module/role_assignment"
  role_assignments = {}
}

module "route_table" {
  source      = "../../module/route_table"
  route_table = {}
}

module "subnet" {
  source = "../../module/subnet"
  subnet = {}
}

module "subnet_association" {
  source              = "../../module/subnet_association"
  subnet_associations = {}
}

module "vm" {
  source      = "../../module/vm"
  windows_vms = {}
}

module "vnet" {
  source = "../../module/vnet"
  vnet   = {}
}

module "waf_policy" {
  source     = "../../module/waf_policy"
  waf_policy = {}
}
