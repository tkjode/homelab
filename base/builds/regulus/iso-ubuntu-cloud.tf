# resource "proxmox_download_file" "ubuntu-cloud-server-iso" {
#  content_type        = "iso"
#  datastore_id        = var.iso_datastore
#  overwrite_unmanaged = true
#  overwrite           = false
#  file_name           = "regulus-stonking-server-cloudimg-amd64.img"
#  node_name           = var.proxmox_node
#  url                 = "https://cloud-images.ubuntu.com/stonking/20260612/stonking-server-cloudimg-amd64.img"
#}

resource "proxmox_download_file" "ubuntu-cloud-server-iso" {
  content_type        = "iso"
  datastore_id        = var.iso_datastore
  overwrite_unmanaged = true
  overwrite           = false
  file_name           = "regulus-tenacious-server-cloudimg-amd64.img"
  node_name           = var.proxmox_node
  url                 = "https://cloud-images.ubuntu.com/daily/server/tenacious/20261201/tenacious-server-cloudimg-amd64.img"
}




