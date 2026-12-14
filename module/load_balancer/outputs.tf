output "load_balancer_ids" {
  description = "Load Balancer IDs keyed by the input map keys."
  value       = { for key, load_balancer in azurerm_lb.load_balancer : key => load_balancer.id }
}

output "backend_pool_ids" {
  description = "Backend pool IDs keyed by load balancer key, then backend pool key."
  value = {
    for lb_key, load_balancer in var.load_balancer : lb_key => {
      for pool_key, pool in load_balancer.backend_pools :
      pool_key => azurerm_lb_backend_address_pool.pool[jsonencode([lb_key, pool_key])].id
    }
  }
}
