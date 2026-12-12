provider "aws" {
  region = "ca-central-1"
}

module "orders_api" {
  source = "../.."

  name           = "orders-api"
  image          = "123456789012.dkr.ecr.ca-central-1.amazonaws.com/orders-api:1.4.2"
  container_port = 8080
  cpu            = 512
  memory         = 1024

  environment = {
    SPRING_PROFILES_ACTIVE = "prod"
  }

  cluster_name          = "platform-prod"
  vpc_id                = "vpc-0abc1234def567890"
  private_subnet_ids    = ["subnet-0aaa1111bbbb2222c", "subnet-0ddd3333eeee4444f"]
  alb_security_group_id = "sg-0123456789abcdef0"

  listener_arn           = "arn:aws:elasticloadbalancing:ca-central-1:123456789012:listener/app/platform/abc/def"
  listener_rule_priority = 110
  path_patterns          = ["/orders", "/orders/*"]
  health_check_path      = "/actuator/health"

  min_capacity = 2
  max_capacity = 8

  tags = {
    Team        = "commerce"
    Environment = "prod"
  }
}

output "orders_api_target_group" {
  value = module.orders_api.target_group_arn
}
