#!/usr/bin/env python3
"""
Deploys CloudWatch dashboard JSON files to AWS.
Supports LocalStack for local testing.
Usage: python deploy_cloudwatch_dashboard.py --dashboard-file cloudwatch/dashboards/emr-platform.json
                                              --name emr-platform-dev
                                              [--endpoint-url http://localhost:4566]
"""
import argparse
import json
import sys
from pathlib import Path

import boto3
from botocore.exceptions import ClientError


def deploy_dashboard(dashboard_file: str, name: str, endpoint_url: str | None) -> None:
    path = Path(dashboard_file)
    if not path.exists():
        print(f"ERROR: Dashboard file not found: {dashboard_file}", file=sys.stderr)
        sys.exit(1)

    body = path.read_text()
    # Validate JSON
    try:
        json.loads(body)
    except json.JSONDecodeError as e:
        print(f"ERROR: Invalid JSON in {dashboard_file}: {e}", file=sys.stderr)
        sys.exit(1)

    kwargs = {}
    if endpoint_url:
        kwargs["endpoint_url"] = endpoint_url

    cw = boto3.client("cloudwatch", **kwargs)

    try:
        cw.put_dashboard(DashboardName=name, DashboardBody=body)
        print(f"Dashboard '{name}' deployed successfully from {dashboard_file}")

        url = f"https://console.aws.amazon.com/cloudwatch/home#dashboards:name={name}"
        print(f"View at: {url}")
    except ClientError as e:
        print(f"ERROR: Failed to deploy dashboard: {e}", file=sys.stderr)
        sys.exit(1)


def main() -> None:
    parser = argparse.ArgumentParser(description="Deploy CloudWatch dashboard JSON to AWS")
    parser.add_argument("--dashboard-file", required=True, help="Path to dashboard JSON file")
    parser.add_argument("--name",           required=True, help="CloudWatch dashboard name")
    parser.add_argument("--endpoint-url",   help="Override endpoint (e.g. LocalStack http://localhost:4566)")
    parser.add_argument("--list",           action="store_true", help="List existing dashboards and exit")
    args = parser.parse_args()

    kwargs = {}
    if args.endpoint_url:
        kwargs["endpoint_url"] = args.endpoint_url

    if args.list:
        cw = boto3.client("cloudwatch", **kwargs)
        dashboards = cw.list_dashboards().get("DashboardEntries", [])
        if dashboards:
            print(f"{'Name':<40} {'Size':>8}")
            print("-" * 50)
            for d in dashboards:
                print(f"{d['DashboardName']:<40} {d['Size']:>8} bytes")
        else:
            print("No dashboards found")
        return

    deploy_dashboard(args.dashboard_file, args.name, args.endpoint_url)


if __name__ == "__main__":
    main()
