variable "vsphere_server" {}
variable "vsphere_user" {}
variable "vsphere_password" {}
variable "datacenter" {}
variable "cluster" {}
variable "datastore" {}

variable "vm_name" {}
variable "vm_cpu" {}
variable "vm_memory" {}
variable "vm_template" {}

variable "domain" {
  default = "local"
}
