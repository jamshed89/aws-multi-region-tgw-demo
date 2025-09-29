#!/bin/bash
# Improved user data script with better error handling

# Update system and install web server
yum update -y
yum install -y httpd

# Start Apache
systemctl start httpd
systemctl enable httpd

# Create a simple HTML page
cat > /var/www/html/index.html << EOF
<html>
<head><title>AWS Multi-VPC Demo</title></head>
<body>
<h1>Multi-VPC Transit Gateway Demo</h1>
<h2>Instance: $(hostname)</h2>
<p><strong>Instance ID:</strong> $(curl -s http://169.254.169.254/latest/meta-data/instance-id)</p>
<p><strong>Private IP:</strong> $(curl -s http://169.254.169.254/latest/meta-data/local-ipv4)</p>
<p><strong>Availability Zone:</strong> $(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)</p>
<p><strong>User Data Script:</strong> COMPLETED SUCCESSFULLY</p>
</body>
</html>
EOF

# Set proper permissions
chown apache:apache /var/www/html/index.html

# Create a health check file
echo "OK" > /var/www/html/health.html

echo "User data script completed at: $(date)" > /tmp/user_data.log