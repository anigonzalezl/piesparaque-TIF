# Infraestructura de PROD en AWS (estructura conceptual, no aplicada).
# QA y UAT usan este mismo archivo con otro terraform.tfvars (máquinas más chicas).

provider "aws" {
  region = "us-east-1"
}

variable "ambiente" {}       # qa, uat o prod
variable "nodos" {}          # cantidad de servidores del cluster
variable "tipo_base" {}      # tamaño de la base de datos

# Red privada donde vive todo
module "red" {
  source = "terraform-aws-modules/vpc/aws"
  name   = "piesparaque-${var.ambiente}"
  cidr   = "10.0.0.0/16"
  azs             = ["us-east-1a", "us-east-1b"]
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24"]
}

# Cluster de Kubernetes donde corren los microservicios
module "kubernetes" {
  source          = "terraform-aws-modules/eks/aws"
  cluster_name    = "piesparaque-${var.ambiente}"
  vpc_id          = module.red.vpc_id
  subnet_ids      = module.red.private_subnets
  eks_managed_node_groups = {
    nodos = { instance_types = ["t3.medium"], min_size = var.nodos, max_size = 4, desired_size = var.nodos }
  }
}

# Base de datos PostgreSQL con réplica de lectura
resource "aws_db_instance" "principal" {
  identifier        = "piesparaque-${var.ambiente}"
  engine            = "postgres"
  instance_class    = var.tipo_base
  allocated_storage = 20
  username          = "pies"
  manage_master_user_password = true
  skip_final_snapshot = true
}

resource "aws_db_instance" "replica" {
  identifier          = "piesparaque-${var.ambiente}-replica"
  replicate_source_db = aws_db_instance.principal.identifier
  instance_class      = var.tipo_base
  skip_final_snapshot = true
}

# Caché Redis para la grilla de clases
resource "aws_elasticache_cluster" "cache" {
  cluster_id      = "piesparaque-${var.ambiente}"
  engine          = "redis"
  node_type       = "cache.t4g.micro"
  num_cache_nodes = 1
}
