terraform {
  required_providers {
    proxmox = {
      source  = "telmate/proxmox"
      version = "3.0.2-rc07"
    }
  }
}
 

provider "proxmox" {
  pm_api_url          = var.pm_api_url
  pm_api_token_id     = var.pm_api_token_id
  pm_api_token_secret = var.pm_api_token_secret
  pm_tls_insecure     = true
}
 

resource "proxmox_vm_qemu" "db_server" {
  # --- Configuración Básica ---
  name        = "db-node-01"
  target_node = "pve0"
  clone       = "ubuntu-2404-template"
  agent       = 1
  start_at_node_boot     = true
 

  # --- Recursos de Hardware (CPU, Memoria y Video) ---
  cpu {
    cores   = 2
    sockets = 1
  }
 

  memory = 4096
 

  vga {
    type = "std"
  }

 
  scsihw = "virtio-scsi-pci"
 

  # --- Almacenamiento (Discos) ---
  # Disco de Sistema
  disk {
    slot     = "scsi0"
    size     = "20G"
    type     = "disk"
    storage  = "local-lvm"
    iothread = true
  }

 
  # Unidad Cloud-Init (El "Driver" necesario)
  disk {
    slot    = "ide2"
    type    = "cloudinit"
    storage = "local-lvm"
  }


  # --- Configuración de Red ---
  network {
    id     = 0
    model  = "virtio"
    bridge = "vmbr0"
  }

 

  # --- Cloud-Init (SO, Usuario y Red Estática) ---
  os_type   = "cloud-init"
  ciuser    = "dbre_admin"
  ipconfig0 = "ip=192.168.1.201/24,gw=192.168.1.1"
 

  sshkeys = <<EOF
  ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDAXmpRbnDaAdbaKHwK+UyzVHUFxAMJVvMGnbnxf0Ty0D7+Y0FRmpSA66BfKjXs5UIgaUGsQDwhzRlNKGN2XvKekBB2Y3mbzlBZ8YIP7RE2xR3XiuxQAOPMfWiqFyYO2x3U0kj8PxAl8kmmPD+bLBk04ADQMFWLpx+1Xeu/5kAaNkCO5cJ0f0HI+Oj0DiJfMExS0rUedj82IIjen2gG1Tz2rZQhJxf0L8IjTStFvsczRLoA6FUa5HF7g+zq3gxz2VaTVT51PaY67J4c3H54s4uDEeBJdwkrDtsByNyZ2t71tDBsAx8A4Nx3hCn429WFt2aN+oWQFIXB0xaEn0lLDiW5vl5ai0XoS4Ndw4yCXcnkwCWwWTEATxc9ZI2wOxeZM+KXr3/exCJWG0+LPtQAHIv/7mvh8NLyCiukR/L+vFbqB/uroF793KZgg9e7R9Li8iqKzHSUMwtQ2+YzEmDhEZpqw0bNfBLsF7aN6v/WmWkzlAtfKwXVPMte+MWn8wJkIxk= dagomez@Daniels-Air.fibertel.com.ar
  EOF


  # --- Control de tiempos para evitar Timeouts ---
  timeouts {
    create = "15m"
    update = "15m"
  }
}

 
