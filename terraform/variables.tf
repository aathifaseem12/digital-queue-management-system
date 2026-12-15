variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "Azure resource group name"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
}

variable "vnet_name" {
  description = "Virtual network name"
  type        = string
}

variable "vnet_address_space" {
  description = "Virtual network address space"
  type        = list(string)
}

variable "subnet_name" {
  description = "Subnet name"
  type        = string
}

variable "subnet_address_prefixes" {
  description = "Subnet address prefixes"
  type        = list(string)
}

variable "public_ip_name" {
  description = "Public IP resource name"
  type        = string
}

variable "nsg_name" {
  description = "Network security group name"
  type        = string
}

variable "ssh_allowed_source" {
  description = "Allowed source IP address for SSH"
  type        = string
}

variable "ssh_port" {
  description = "SSH destination port"
  type        = string
}

variable "frontend_port" {
  description = "Frontend destination port"
  type        = string
}

variable "backend_port" {
  description = "Backend destination port"
  type        = string
}

variable "nic_name" {
  description = "Network interface name"
  type        = string
}

variable "vm_name" {
  description = "Virtual machine name"
  type        = string
}

variable "vm_size" {
  description = "Azure virtual machine size"
  type        = string
}

variable "admin_username" {
  description = "Virtual machine administrator username"
  type        = string
}

variable "public_key_path" {
  description = "Path to the SSH public key"
  type        = string
}

variable "os_disk_type" {
  description = "Operating system disk storage type"
  type        = string
}

variable "image_publisher" {
  description = "Ubuntu image publisher"
  type        = string
}

variable "image_offer" {
  description = "Ubuntu image offer"
  type        = string
}

variable "image_sku" {
  description = "Ubuntu image SKU"
  type        = string
}

variable "image_version" {
  description = "Ubuntu image version"
  type        = string
}
