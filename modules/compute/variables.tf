variable "resource_group_name" {
  description = "Name der Resource Group"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
}

variable "vm_name" {
  description = "Name der Virtual Machine"
  type        = string
}

variable "vm_size" {
  description = "Größe der VM (z.B. Standard_B2s)"
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Administrator-Benutzername"
  type        = string
}

variable "admin_ssh_public_key" {
  description = "Öffentlicher SSH-Schlüssel"
  type        = string
  sensitive   = true
}

variable "subnet_id" {
  description = "ID des Subnets, in dem die VM platziert wird"
  type        = string
}

variable "nic_name" {
  description = "Name der Network Interface Card"
  type        = string
}

variable "enable_public_ip" {
  description = "Ob eine öffentliche IP erstellt werden soll"
  type        = bool
  default     = false
}

variable "public_ip_name" {
  description = "Name der öffentlichen IP-Adresse"
  type        = string
  default     = ""
}

variable "os_disk_type" {
  description = "Storage Account Type für den OS-Disk"
  type        = string
  default     = "Premium_LRS"

  validation {
    condition     = contains(["Standard_LRS", "StandardSSD_LRS", "Premium_LRS"], var.os_disk_type)
    error_message = "os_disk_type muss Standard_LRS, StandardSSD_LRS oder Premium_LRS sein."
  }
}

variable "source_image" {
  description = "Quell-Image für die VM"
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}

variable "tags" {
  description = "Tags für die Compute-Ressourcen"
  type        = map(string)
  default     = {}
}
