#!/bin/bash
# Update package manager
apt-get update -y

# Install Nginx
apt-get install -y nginx

# Start Nginx service
systemctl start nginx
systemctl enable nginx

# Create custom HTML page
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>Terraform Nginx Server</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 0;
            padding: 0;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        .container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.2);
            text-align: center;
        }
        h1 {
            color: #333;
            margin: 0;
            font-size: 2.5em;
        }
        p {
            color: #666;
            margin: 20px 0 0 0;
            font-size: 1.1em;
        }
        .footer {
            margin-top: 30px;
            color: #999;
            font-size: 0.9em;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>${custom_message}</h1>
        <p>✓ Nginx is running successfully</p>
        <div class="footer">
            <p>Infrastructure as Code | Terraform Managed</p>
        </div>
    </div>
</body>
</html>
EOF

# Set correct permissions
chown www-data:www-data /var/www/html/index.html
chmod 644 /var/www/html/index.html
