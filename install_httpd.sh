#!/bin/bash
dnf install -y httpd
systemctl start httpd
systemctl enable httpd
echo "<h1>Deployed with Terraform</h1>" > /var/www/html/index.html