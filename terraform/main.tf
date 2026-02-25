terraform {
  required_version = ">= 1.0"
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "~> 5.0"
    }
  }

  backend "local" {
    path = "terraform.tfstate"
  }
}

provider "oci" {
  tenancy_ocid         = var.tenancy_ocid
  user_ocid            = var.user_ocid
  private_key_path     = var.private_key_path
  fingerprint          = var.fingerprint
  region               = var.region
}

# Data sources
data "oci_identity_availability_domains" "ads" {
  compartment_id = var.compartment_id
}

data "oci_core_images" "ubuntu_images" {
  compartment_id           = var.compartment_id
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "22.04"
  shape                    = "VM.Standard.E2.1.Micro"
  state                    = "AVAILABLE"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}

# VCN (Virtual Cloud Network)
resource "oci_core_vcn" "pyladies_vcn" {
  compartment_id = var.compartment_id
  cidr_blocks    = ["10.0.0.0/16"]
  display_name   = "pyladies-seoul-vcn"
  dns_label      = "pyladiesvcn"

  freeform_tags = {
    "Project" = "PyLadies-Seoul"
  }
}

# Internet Gateway
resource "oci_core_internet_gateway" "pyladies_ig" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.pyladies_vcn.id
  display_name   = "pyladies-seoul-ig"

  freeform_tags = {
    "Project" = "PyLadies-Seoul"
  }
}

# Route Table
resource "oci_core_route_table" "pyladies_rt" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.pyladies_vcn.id
  display_name   = "pyladies-seoul-rt"

  route_rules {
    destination       = "0.0.0.0/0"
    destination_type  = "CIDR_BLOCK"
    network_entity_id = oci_core_internet_gateway.pyladies_ig.id
  }

  freeform_tags = {
    "Project" = "PyLadies-Seoul"
  }
}

# Security List
resource "oci_core_security_list" "pyladies_sl" {
  compartment_id = var.compartment_id
  vcn_id         = oci_core_vcn.pyladies_vcn.id
  display_name   = "pyladies-seoul-sl"

  # Egress Rules
  egress_security_rules {
    destination = "0.0.0.0/0"
    protocol    = "all"
  }

  # Ingress Rules
  ingress_security_rules {
    protocol = "6" # TCP
    source   = "0.0.0.0/0"

    tcp_options {
      min = 22
      max = 22
    }
  }

  ingress_security_rules {
    protocol = "6" # TCP
    source   = "0.0.0.0/0"

    tcp_options {
      min = 80
      max = 80
    }
  }

  ingress_security_rules {
    protocol = "6" # TCP
    source   = "0.0.0.0/0"

    tcp_options {
      min = 443
      max = 443
    }
  }

  freeform_tags = {
    "Project" = "PyLadies-Seoul"
  }
}

# Subnet
resource "oci_core_subnet" "pyladies_subnet" {
  compartment_id      = var.compartment_id
  vcn_id              = oci_core_vcn.pyladies_vcn.id
  cidr_block          = "10.0.1.0/24"
  display_name        = "pyladies-seoul-subnet"
  dns_label           = "pyladiessubnet"
  route_table_id      = oci_core_route_table.pyladies_rt.id
  security_list_ids   = [oci_core_security_list.pyladies_sl.id]
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name

  freeform_tags = {
    "Project" = "PyLadies-Seoul"
  }
}

# Compute Instance
resource "oci_core_instance" "pyladies_instance" {
  availability_domain = data.oci_identity_availability_domains.ads.availability_domains[0].name
  compartment_id      = var.compartment_id
  display_name        = "pyladies-seoul-server"
  shape               = "VM.Standard.E2.1.Micro"

  create_vnic_details {
    subnet_id        = oci_core_subnet.pyladies_subnet.id
    display_name     = "pyladies-seoul-vnic"
    assign_public_ip = true
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.ubuntu_images.images[0].id
  }

  metadata = {
    ssh_authorized_keys = var.ssh_public_key
    user_data = base64encode(templatefile("${path.module}/cloud-init.yaml", {
      docker_compose_content = base64encode(file("${path.module}/../docker-compose.prod.yml"))
    }))
  }

  freeform_tags = {
    "Project" = "PyLadies-Seoul"
  }
}

# Load Balancer (Optional - for production use)
resource "oci_load_balancer_load_balancer" "pyladies_lb" {
  count          = var.enable_load_balancer ? 1 : 0
  compartment_id = var.compartment_id
  display_name   = "pyladies-seoul-lb"
  shape          = "flexible"
  subnet_ids     = [oci_core_subnet.pyladies_subnet.id]

  shape_details {
    maximum_bandwidth_in_mbps = 10
    minimum_bandwidth_in_mbps = 10
  }

  freeform_tags = {
    "Project" = "PyLadies-Seoul"
  }
}