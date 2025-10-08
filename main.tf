# Load vSphere data object
data "vsphere_datacenter" "dc" {
  name = var.datacenter
}

data "vsphere_datastore" "datastore" {
  name          = var.datastore
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_compute_cluster" "cluster" {
  name          = var.cluster
  datacenter_id = data.vsphere_datacenter.dc.id
}

data "vsphere_network" "network" {
  name          = "VM Network"
  datacenter_id = data.vsphere_datacenter.dc.id
}

# data "vsphere_network" "student_net" {
#   for_each      = toset([for i in range(1, 8) : "dPG-Student${i}"])
#   name          = each.key
#   datacenter_id = data.vsphere_datacenter.dc.id
# }

# Load VM Template
data "vsphere_virtual_machine" "template" {
  name          = var.vm_template
  datacenter_id = data.vsphere_datacenter.dc.id
}

# Create a folder for VMs 
data "vsphere_folder" "basic_linux" {
  path          = "basic-linux"
  datacenter_id = data.vsphere_datacenter.dc.id
  type          = "vm"
}

# Create ONE VM
resource "vsphere_virtual_machine" "vm" {
  count = 7
  name  = "basic-linux-${count.index + 1}"
  # name             = var.vm_name
  resource_pool_id = data.vsphere_compute_cluster.cluster.resource_pool_id
  datastore_id     = data.vsphere_datastore.datastore.id

  num_cpus = var.vm_cpu
  memory   = var.vm_memory
  guest_id = "debian12_64Guest"

  # network_interface {
  #   network_id   = data.vsphere_network.student_net["dPG-Student${count.index + 1}"].id
  #   adapter_type = "vmxnet3"
  # }

  network_interface {
    network_id   = data.vsphere_network.network.id
    adapter_type = "vmxnet3"
  }

  disk {
    label            = "disk0"
    size             = data.vsphere_virtual_machine.template.disks[0].size
    thin_provisioned = true # Disk grows as needed
  }

  clone {
    template_uuid = data.vsphere_virtual_machine.template.id
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = all
  }

  folder = resource.vsphere_folder.basic_linux.path
}

resource "vsphere_folder" "sys_harden" {
  path          = "sys-harden"
  datacenter_id = data.vsphere_datacenter.dc.id
  type          = "vm"

}

resource "vsphere_virtual_machine" "syshardening" {
  count = 7
  name  = "sys-harden${count.index + 1}"
  # name             = var.vm_name
  resource_pool_id = data.vsphere_compute_cluster.cluster.resource_pool_id
  datastore_id     = data.vsphere_datastore.datastore.id

  num_cpus = var.vm_cpu
  memory   = var.vm_memory
  guest_id = "other6xLinux64Guest"

  # network_interface {
  #   network_id   = data.vsphere_network.student_net["dPG-Student${count.index + 1}"].id
  #   adapter_type = "vmxnet3"
  # }

  network_interface {
    network_id   = data.vsphere_network.network.id
    adapter_type = "vmxnet3"
  }

  disk {
    label            = "disk0"
    size             = data.vsphere_virtual_machine.template.disks[0].size
    thin_provisioned = true # Disk grows as needed
  }

  clone {
    template_uuid = data.vsphere_virtual_machine.template.id
  }

  lifecycle {
    prevent_destroy = true
  }

  folder = resource.vsphere_folder.sys_harden.path
}
