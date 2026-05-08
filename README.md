# platform-monitoring-as-code

CloudWatch dashboards, New Relic dashboards, and alerting configs managed as code. Covers EMR data platform observability and Databricks platform health — patterns built from production monitoring setups in regulated financial environments.

Dashboards are deployable to real AWS or LocalStack locally.

## Architecture

```mermaid
graph LR
    subgraph "Data Sources"
        EMR[AWS EMR Metrics]
        EC2[EC2 CPU/Memory]
        DB[Databricks Custom Events]
        ALB[ALB Request Metrics]
    end

    subgraph "Monitoring Layers"
        CW[CloudWatch Dashboards + Alarms]
        NR[New Relic Dashboards]
    end

    subgraph "Alerting"
        SNS[SNS Topics]
        SLACK[Slack Webhook]
        PD[PagerDuty]
    end

    EMR --> CW
    EC2 --> CW
    ALB --> CW
    DB --> NR
    CW --> SNS --> SLACK
    SNS --> PD
```

## Contents

| Path | Description |
|------|-------------|
| `cloudwatch/dashboards/emr-platform.json` | EMR cluster health: unhealthy nodes, YARN memory, CPU, S3 I/O, app failures |
| `cloudwatch/alarms/emr-alarms.tf` | Terraform-managed alarms: unhealthy nodes, failed apps, low YARN memory, high CPU |
| `newrelic/dashboards/databricks-platform.json` | Databricks: failed jobs billboard, top failing jobs/users, cluster utilization, idle cluster detection |
| `scripts/deploy_cloudwatch_dashboard.py` | CLI deployer for CloudWatch dashboard JSON — LocalStack compatible |

## Quick Start

### Deploy CloudWatch Dashboard (LocalStack)
```bash
docker run -d -p 4566:4566 -e SERVICES=cloudwatch localstack/localstack:3.4

pip install boto3
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1

python scripts/deploy_cloudwatch_dashboard.py \
  --dashboard-file cloudwatch/dashboards/emr-platform.json \
  --name emr-platform-dev \
  --endpoint-url http://localhost:4566

# List deployed dashboards
python scripts/deploy_cloudwatch_dashboard.py --list --endpoint-url http://localhost:4566
```

### Deploy Alarms via Terraform
```bash
cd cloudwatch/alarms
terraform init
terraform apply \
  -var="cluster_id=j-XXXXX" \
  -var="cluster_name=data-platform-spark" \
  -var="sns_topic_arn=arn:aws:sns:us-east-1:123456789:alerts"
```

### Import New Relic Dashboard
Use the [New Relic Terraform provider](https://registry.terraform.io/providers/newrelic/newrelic/latest) or import via the NR1 CLI:
```bash
nr1 nerdgraph query --body "$(cat newrelic/dashboards/databricks-platform.json)"
```
