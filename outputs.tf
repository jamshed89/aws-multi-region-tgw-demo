# outputs.tf - UPDATED FOR SINGLE REGION
output "vpc_details" {
  description = "Details of created VPCs"
  value = {
    for k, vpc in aws_vpc.this : k => {
      id         = vpc.id
      cidr_block = vpc.cidr_block
      role       = var.vpcs[k].instance_role
    }
  }
}

output "transit_gateway" {
  description = "Transit Gateway details"
  value = {
    id  = aws_ec2_transit_gateway.main.id
    arn = aws_ec2_transit_gateway.main.arn
  }
}

output "instance_connection_details" {
  description = "EC2 instance connection details"
  value = {
    for k, instance in aws_instance.this : k => {
      instance_id   = instance.id
      public_ip     = instance.public_ip
      private_ip    = instance.private_ip
      instance_role = instance.tags.Role
      ssh_command   = "ssh -i ${var.ssh_key_name}.pem ec2-user@${instance.public_ip}"
    }
  }
}

output "connectivity_test_commands" {
  description = "Commands to test the setup"
  value = <<EOT

=== Multi-VPC Transit Gateway Demo Complete! ===

Resources Created:
- 3 VPCs in eu-west-2 (London)
- 1 Transit Gateway
- 3 EC2 instances with different roles

Test Connectivity:
1. Access web interfaces below
2. SSH to instances and test network connectivity
3. Verify instances can communicate via Transit Gateway

Web Interfaces:
${join("\n", [for k, instance in aws_instance.this : "  - ${instance.tags.Role}: http://${instance.public_ip}/"])}

SSH Commands:
${join("\n", [for k, instance in aws_instance.this : "  - ${instance.tags.Role}: ssh -i ${var.ssh_key_name}.pem ec2-user@${instance.public_ip}"])}

EOT
}