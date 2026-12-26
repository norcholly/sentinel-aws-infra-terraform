"""Sentinel AWS Infra — architecture diagram (docs/architecture.png).

Run from the repo root:  python3 docs/architecture.py
Needs: pip install diagrams  +  Graphviz (sudo apt install graphviz)
"""

from diagrams import Cluster, Diagram, Edge
from diagrams.aws.compute import EC2
from diagrams.aws.database import Dynamodb
from diagrams.aws.management import (
    Cloudwatch,
    CloudwatchAlarm,
    CloudwatchLogs,
    SystemsManager,
)
from diagrams.aws.network import ALB, InternetGateway, PrivateSubnet, PublicSubnet
from diagrams.aws.security import IAMRole
from diagrams.aws.storage import S3
from diagrams.onprem.client import User, Users
from diagrams.onprem.iac import Terraform

# ---- Style -----------------------------------------------------------------
FONT = "Helvetica"

graph_attr = {
    "fontname": FONT,
    "fontsize": "20",
    "labelloc": "t",
    "pad": "0.8",
    "nodesep": "0.8",
    "ranksep": "1.1",
    "splines": "spline",
    "bgcolor": "white",
}
node_attr = {"fontname": FONT, "fontsize": "12"}
edge_attr = {"fontname": FONT, "fontsize": "11"}

# One colour per flow, so the legend in the README stays simple
TRAFFIC = "#1f6feb"  # user traffic
EGRESS = "#8c959f"  # outbound from EC2
MGMT = "#8250df"  # SSH-less management (SSM)
OBS = "#bf8700"  # observability
IAC = "#cf222e"  # Terraform / state

VPC_STYLE = {"bgcolor": "#f0f7ff", "pencolor": "#1f6feb", "fontname": FONT}
PUBLIC_STYLE = {"bgcolor": "#e6f4ea", "pencolor": "#2da44e", "fontname": FONT}
PRIVATE_STYLE = {"bgcolor": "#f6f8fa", "pencolor": "#8c959f", "fontname": FONT}
AZ_STYLE = {"bgcolor": "white", "style": "dashed", "fontname": FONT}
PLAIN = {"bgcolor": "#fffdf5", "fontname": FONT}

with Diagram(
    "Sentinel AWS Infrastructure — Terraform (dev · eu-central-1)",
    filename="docs/architecture",
    outformat="png",
    direction="LR",
    show=False,
    graph_attr=graph_attr,
    node_attr=node_attr,
    edge_attr=edge_attr,
):
    end_users = Users("End Users")
    engineer = User("DevOps Engineer")
    tf = Terraform("Terraform CLI\n+ Trivy (0 CRITICAL)")

    with Cluster("AWS Cloud · eu-central-1"):

        # ---- Remote state (separate bootstrap/ project) ----------------------
        with Cluster("Remote State · bootstrap/", graph_attr=PLAIN):
            s3_state = S3("State Bucket\nSSE-S3 · Versioning\nPublic Access Block\nprevent_destroy")
            ddb_lock = Dynamodb("Lock Table\nsentinel-tf-locks")

        # ---- Network (modules/vpc + modules/compute) -------------------------
        with Cluster("VPC 10.0.0.0/16 · modules/vpc", graph_attr=VPC_STYLE):
            igw = InternetGateway("Internet Gateway")
            alb = ALB("Application LB\ninternet-facing · 2 AZ\nalb-sg: :80 ← 0.0.0.0/0")

            with Cluster("AZ a", graph_attr=AZ_STYLE):
                with Cluster("Public 10.0.1.0/24\nRT: 0.0.0.0/0 → IGW", graph_attr=PUBLIC_STYLE):
                    ec2 = EC2(
                        "EC2 t3.micro · Ubuntu 24.04\n"
                        "Docker nginx:alpine :8000 /health\n"
                        "app-sg: :8000 ← alb-sg only\n"
                        "No SSH · IMDSv2 · EBS encrypted"
                    )
                with Cluster("Private 10.0.10.0/24\nRT: local only (no NAT)", graph_attr=PRIVATE_STYLE):
                    PrivateSubnet("reserved\n(no workloads yet)")

            with Cluster("AZ b", graph_attr=AZ_STYLE):
                with Cluster("Public 10.0.2.0/24\nRT: 0.0.0.0/0 → IGW", graph_attr=PUBLIC_STYLE):
                    alb_az_b = PublicSubnet("ALB node\n(2nd AZ)")
                with Cluster("Private 10.0.20.0/24\nRT: local only (no NAT)", graph_attr=PRIVATE_STYLE):
                    PrivateSubnet("reserved\n(no workloads yet)")

        # ---- Regional services (outside the VPC) -----------------------------
        with Cluster("Access · modules/security", graph_attr=PLAIN):
            ssm = SystemsManager("SSM Session Manager")
            iam = IAMRole("Instance Profile\nAmazonSSMManagedInstanceCore")

        with Cluster("Observability · modules/observability", graph_attr=PLAIN):
            cw = Cloudwatch("CloudWatch Metrics\nCPUUtilization")
            cw_alarm = CloudwatchAlarm("Alarm\nCPU > 80% (2 × 5 min)")
            CloudwatchLogs("Log Group /sentinel/dev/app\n7-day retention\n(log shipping: planned)")

    # ---- Flows ---------------------------------------------------------------
    # 1) User traffic
    end_users >> Edge(label="HTTP :80", color=TRAFFIC, penwidth="2") >> igw
    igw >> Edge(color=TRAFFIC, penwidth="2") >> alb
    alb >> Edge(label=":8000 · health check /health", color=TRAFFIC, penwidth="2") >> ec2
    alb - Edge(label="same ALB", color=TRAFFIC, style="dotted") - alb_az_b

    # 2) Outbound from EC2 (public IP, no NAT): apt, Docker Hub, SSM agent
    ec2 >> Edge(label="egress via public IP\napt · Docker Hub · SSM", color=EGRESS, style="dashed") >> igw

    # 3) SSH-less management
    engineer >> Edge(label="aws ssm start-session\n(no port 22)", color=MGMT, style="dashed") >> ssm
    ssm - Edge(label="agent connects out (443)", color=MGMT, style="dashed") - ec2
    iam - Edge(label="attached", color=MGMT, style="dotted") - ec2

    # 4) Observability
    ec2 >> Edge(label="metrics", color=OBS, style="dotted") >> cw
    cw >> Edge(color=OBS, style="dotted") >> cw_alarm

    # 5) Infrastructure as Code
    engineer >> Edge(label="plan / apply", color=IAC) >> tf
    tf >> Edge(label="state", color=IAC, style="dashed") >> s3_state
    tf >> Edge(label="lock", color=IAC, style="dashed") >> ddb_lock
