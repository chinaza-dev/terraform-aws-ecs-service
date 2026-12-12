# terraform-aws-ecs-service

A reusable Terraform module that deploys one containerised service to **AWS ECS Fargate** behind an existing Application Load Balancer — the building block I reach for when a team needs a new API in a shared cluster.

## What it creates

| Resource | Notes |
|---|---|
| ECS task definition + service | Fargate, private subnets, no public IP, deployment circuit breaker with automatic rollback |
| ALB target group + listener rule | Path-based routing on an existing listener, configurable health check |
| Security group | Ingress only from the ALB's security group on the container port |
| IAM roles | Separate execution role (image pull, logs) and task role (app permissions, empty by default) |
| CloudWatch log group | Configurable retention |
| Application Auto Scaling | Target tracking on average CPU between min and max capacity |

## Usage

```hcl
module "orders_api" {
  source = "github.com/chinaza-dev/terraform-aws-ecs-service"

  name           = "orders-api"
  image          = "123456789012.dkr.ecr.ca-central-1.amazonaws.com/orders-api:1.4.2"
  container_port = 8080

  cluster_name          = "platform-prod"
  vpc_id                = "vpc-..."
  private_subnet_ids    = ["subnet-...", "subnet-..."]
  alb_security_group_id = "sg-..."

  listener_arn           = "arn:aws:elasticloadbalancing:..."
  listener_rule_priority = 110
  path_patterns          = ["/orders", "/orders/*"]
}
```

A complete example is in [`examples/basic`](examples/basic/main.tf).

## Key inputs

| Name | Default | Description |
|---|---|---|
| `name` | — | Service name (lowercase, hyphens) |
| `image` | — | Container image URI |
| `cpu` / `memory` | `256` / `512` | Fargate task size |
| `min_capacity` / `max_capacity` | `2` / `6` | Autoscaling bounds |
| `cpu_target_percent` | `60` | Target average CPU |
| `health_check_path` | `/health` | Target group health check |
| `task_policy_json` | `null` | Least-privilege IAM policy for the app |

See `variables.tf` for the full list and `outputs.tf` for outputs (target group, security group, task role, log group).

## Design choices

- **Least privilege:** the task role has no permissions until you pass a policy; the execution role only has the AWS-managed ECS execution policy.
- **Safe deploys:** the deployment circuit breaker rolls back automatically if new tasks fail health checks.
- **Autoscaling owns the count:** `desired_count` is ignored after creation so `terraform apply` never fights the autoscaler.

## Validation

CI runs `terraform init -backend=false` and `terraform validate` on the module and the example.
