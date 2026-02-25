output "instance_public_ip" {
  description = "Public IP address of the instance"
  value       = oci_core_instance.pyladies_instance.public_ip
}

output "instance_private_ip" {
  description = "Private IP address of the instance"
  value       = oci_core_instance.pyladies_instance.private_ip
}

output "instance_id" {
  description = "OCID of the instance"
  value       = oci_core_instance.pyladies_instance.id
}

output "vcn_id" {
  description = "OCID of the VCN"
  value       = oci_core_vcn.pyladies_vcn.id
}

output "subnet_id" {
  description = "OCID of the subnet"
  value       = oci_core_subnet.pyladies_subnet.id
}

output "load_balancer_ip" {
  description = "IP address of the load balancer"
  value       = var.enable_load_balancer ? oci_load_balancer_load_balancer.pyladies_lb[0].ip_address_details[0].ip_address : null
}