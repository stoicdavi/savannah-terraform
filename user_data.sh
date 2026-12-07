#!/bin/bash

# Exit if any command fails
set -euxo pipefail

# Update installed packages
yum update -y

# Install Nginx (Amazon Linux 2 provides it via amazon-linux-extras)
amazon-linux-extras install -y nginx1

# Enable Nginx to start automatically
systemctl enable nginx

# Start Nginx
systemctl start nginx

# Create a custom webpage
cat > /usr/share/nginx/html/index.html <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Terraform AWS Lab</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f6f8;
            text-align: center;
            padding: 80px;
        }

        .container {
            background: white;
            padding: 40px;
            border-radius: 12px;
            max-width: 650px;
            margin: auto;
        }

        h1 {
            color: #232f3e;
        }

        p {
            color: #555;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>Welcome to My Terraform AWS Lab!</h1>
        <p>This EC2 instance was provisioned using Terraform.</p>
        <p>Nginx was installed automatically using EC2 User Data.</p>
        <p>Infrastructure as Code in action!</p>
    </div>
</body>
</html>
EOF

# Confirm Nginx is running
systemctl status nginx --no-pager
