module "rg" {
  source = "../../module/rg"
  rg     = var.rg

}

module "vnet" {
  source     = "../../module/vnet"
  vnet       = var.vnet
  depends_on = [module.rg]

}

module "subnet" {
  source     = "../../module/subnet"
  subnet     = var.subnet
  depends_on = [module.vnet]

}
module "nic" {
  source     = "../../module/nic"
  nic        = var.nic
  depends_on = [module.subnet]
}

module "vm" {
  source     = "../../module/vm"
  vm         = var.vm
  depends_on = [module.nic]

}
