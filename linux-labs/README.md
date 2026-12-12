# Linux Labs

- Infrasctructure for my linux labs

## Infra to provision

- EC2 instance: ubuntu lts server
- EBS volume: persistance
- One public subnet: host ec2 instance
- IGW: internet connectivity
- Security group: control inbound and outbound traffic
- VPC: isolated virtual network
- Route table: route internet traffic through igw
- Route table association: Associate routing config with subnet
- SSH keypair: secure remote authentication
