module "rg" {
  source = "../module/rg"
  rg     = var.rg
}

module "vnet" {
  source     = "../module/vnet"
  vnet       = var.vnet
  depends_on = [module.rg]
}
module "peering" {
  source       = "../module/peering"
  vnet_peering = var.vnet_peering
  depends_on   = [module.vnet]
}

module "subnet" {
  source     = "../module/subnet"
  subnet     = var.subnet
  depends_on = [module.vnet]

}

# module "firewall" {
#   source     = "../module/firewall"
#   firewall   = var.firewall
#   depends_on = [module.subnet]

# }

module "nic" {
  source     = "../module/nic"
  nic        = var.nic
  depends_on = [module.subnet]
}
module "vm" {
  source     = "../module/vm"
  vm         = var.vm
  depends_on = [module.nic]

}

module "acr" {
  source     = "../module/acr"
  acr        = var.acr
  depends_on = [module.rg]

}

module "aks" {
  source     = "../module/aks"
  aks        = var.aks
  depends_on = [module.subnet]

}