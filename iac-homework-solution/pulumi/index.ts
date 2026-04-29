import * as pulumi from "@pulumi/pulumi";
import * as aws from "@pulumi/aws";

const config = new pulumi.Config();

const project = config.get("project") ?? "iac-homework";
const environment = config.get("environment") ?? "dev";
const stackId = config.require("stackId");
const ownerName = config.require("ownerName");
const vpcCidr = config.get("vpcCidr") ?? "10.20.0.0/16";
const publicSubnetCidr = config.get("publicSubnetCidr") ?? "10.20.1.0/24";
const instanceType = config.get("instanceType") ?? "t3.micro";
const allowedHttpCidr = config.get("allowedHttpCidr") ?? "0.0.0.0/0";

const name = `${project}-${environment}-${stackId}`;
const commonTags: Record<string, string> = {
  Project: project,
  Environment: environment,
  StackId: stackId,
  Owner: ownerName,
  ManagedBy: "pulumi",
};

function withName(resourceName: string, extra?: Record<string, string>): Record<string, string> {
  return {
    ...commonTags,
    ...(extra ?? {}),
    Name: resourceName,
  };
}

const zones = aws.getAvailabilityZones({ state: "available" });

const vpc = new aws.ec2.Vpc(`${name}-vpc`, {
  cidrBlock: vpcCidr,
  enableDnsHostnames: true,
  enableDnsSupport: true,
  tags: withName(`${name}-vpc`),
});

const internetGateway = new aws.ec2.InternetGateway(`${name}-igw`, {
  vpcId: vpc.id,
  tags: withName(`${name}-igw`),
});

const publicSubnet = new aws.ec2.Subnet(`${name}-public-subnet`, {
  vpcId: vpc.id,
  cidrBlock: publicSubnetCidr,
  availabilityZone: zones.then(z => z.names[0]),
  mapPublicIpOnLaunch: true,
  tags: withName(`${name}-public-subnet`, { Tier: "public" }),
});

const publicRouteTable = new aws.ec2.RouteTable(`${name}-public-rt`, {
  vpcId: vpc.id,
  routes: [
    {
      cidrBlock: "0.0.0.0/0",
      gatewayId: internetGateway.id,
    },
  ],
  tags: withName(`${name}-public-rt`),
});

new aws.ec2.RouteTableAssociation(`${name}-public-rta`, {
  subnetId: publicSubnet.id,
  routeTableId: publicRouteTable.id,
});

const securityGroup = new aws.ec2.SecurityGroup(`${name}-web-sg`, {
  description: "Allow HTTP traffic to the IaC homework web server",
  vpcId: vpc.id,
  ingress: [
    {
      protocol: "tcp",
      fromPort: 80,
      toPort: 80,
      cidrBlocks: [allowedHttpCidr],
      description: "Allow HTTP from configured CIDR",
    },
  ],
  egress: [
    {
      protocol: "-1",
      fromPort: 0,
      toPort: 0,
      cidrBlocks: ["0.0.0.0/0"],
      description: "Allow all outbound IPv4 traffic",
    },
  ],
  tags: withName(`${name}-web-sg`),
});

const ami = aws.ec2.getAmiOutput({
  mostRecent: true,
  owners: ["amazon"],
  filters: [
    { name: "name", values: ["al2023-ami-2023.*-x86_64"] },
    { name: "architecture", values: ["x86_64"] },
    { name: "root-device-type", values: ["ebs"] },
    { name: "virtualization-type", values: ["hvm"] },
  ],
});

const userData = `#!/bin/bash
set -euxo pipefail

dnf update -y
dnf install -y nginx

cat > /usr/share/nginx/html/index.html <<'HTML'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>IaC Homework</title>
  </head>
  <body>
    <main>
      <h1>Hi, I am ${ownerName} and this is my IaC</h1>
      <p>This page was deployed with Pulumi, AWS EC2, a VPC, a public subnet, an internet gateway, routes, and a security group.</p>
    </main>
  </body>
</html>
HTML

systemctl enable nginx
systemctl restart nginx
`;

const instance = new aws.ec2.Instance(`${name}-web-vm`, {
  ami: ami.id,
  instanceType,
  subnetId: publicSubnet.id,
  vpcSecurityGroupIds: [securityGroup.id],
  associatePublicIpAddress: true,
  userData,
  userDataReplaceOnChange: true,
  tags: withName(`${name}-web-vm`, { Role: "webserver" }),
});

export const publicIp = instance.publicIp;
export const webUrl = pulumi.interpolate`http://${instance.publicIp}`;
export const instanceId = instance.id;
export const vpcId = vpc.id;
export const publicSubnetId = publicSubnet.id;
