# Compute module: security group, Ubuntu EC2 and Nginx via user data

# 1. Security group: allow HTTP in, all traffic out
resource "aws_security_group" "web_sg" {
  name_prefix = "${var.environment}-${var.server_name}-sg-"
  description = "Security Group allowing inbound HTTP traffic and full outbound egress"
  vpc_id      = var.vpc_id

  # Allow HTTP from anywhere
  ingress {
    description = "Allow HTTP inbound traffic"
    from_port   = var.web_port
    to_port     = var.web_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic (for updates and Nginx packages)
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name        = "sg-${var.environment}-${var.server_name}"
      Environment = var.environment
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}

# 2. Latest Ubuntu 22.04 LTS AMI from Canonical
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical owner ID

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 3. EC2 instance with Nginx installed via user data
resource "aws_instance" "web" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  associate_public_ip_address = true

  # Startup script
  user_data = <<-EOF
              #!/bin/bash
              set -e
              # Update packages and install Nginx
              apt-get update -y
              apt-get install -y nginx

              # Create a welcome page
              cat << 'HTML' > /var/www/html/index.html
              <!DOCTYPE html>
              <html lang="en">
              <head>
                <meta charset="UTF-8">
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Terraform AWS Project</title>
                <style>
                  body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; background: #0f172a; color: #f8fafc; margin: 0; padding: 2rem; display: flex; justify-content: center; align-items: center; min-height: 80vh; }
                  .card { background: #1e293b; border-radius: 16px; padding: 2.5rem; max-width: 600px; width: 100%; box-shadow: 0 10px 25px rgba(0,0,0,0.5); border: 1px solid #334155; }
                  .badge { background: #10b981; color: #022c22; padding: 0.35rem 0.85rem; border-radius: 9999px; font-weight: bold; font-size: 0.85rem; display: inline-block; margin-bottom: 1rem; }
                  h1 { margin: 0 0 1rem; font-size: 1.75rem; color: #38bdf8; }
                  p { color: #94a3b8; line-height: 1.6; font-size: 1rem; margin-bottom: 1.5rem; }
                  .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; margin-top: 1rem; border-top: 1px solid #334155; padding-top: 1.25rem; }
                  .item { background: #0f172a; padding: 0.75rem 1rem; border-radius: 8px; border: 1px solid #1e293b; }
                  .item span { display: block; font-size: 0.75rem; color: #64748b; }
                  .item strong { color: #e2e8f0; font-size: 0.95rem; }
                  .footer { text-align: center; margin-top: 1.5rem; font-size: 0.8rem; color: #64748b; }
                </style>
              </head>
              <body>
                <div class="card">
                  <div class="badge">Live & Running</div>
                  <h1>Terraform AWS Mini Project</h1>
                  <p>The whole infrastructure was deployed successfully from scratch (100% Greenfield), connecting the VPC, EC2 and RDS modules with best practices.</p>
                  <div class="grid">
                    <div class="item"><span>Web Server</span><strong>Nginx on Ubuntu 22.04</strong></div>
                    <div class="item"><span>Environment</span><strong>${var.environment}</strong></div>
                    <div class="item"><span>Instance Type</span><strong>${var.instance_type}</strong></div>
                    <div class="item"><span>IaC</span><strong>Terraform Modules</strong></div>
                  </div>
                  <div class="footer">DevOps & Cloud Engineering Architecture Project</div>
                </div>
              </body>
              </html>
              HTML

              # Enable and start Nginx
              systemctl enable nginx
              systemctl restart nginx
              EOF

  user_data_replace_on_change = true

  tags = merge(
    var.tags,
    {
      Name        = "ec2-${var.environment}-${var.server_name}"
      Environment = var.environment
    }
  )
}
