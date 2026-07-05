#!/bin/bash

# Create screenshots directory
mkdir -p screenshots

# Function to take screenshot
take_screenshot() {
    local step_name=$1
    local filename=$2
    
    echo ""
    echo "Taking screenshot: $filename"
    
    if command -v gnome-screenshot &> /dev/null; then
        gnome-screenshot -f "screenshots/$filename"
        echo "Screenshot saved: screenshots/$filename"
    elif command -v import &> /dev/null; then
        import -window root "screenshots/$filename"
        echo "Screenshot saved: screenshots/$filename"
    elif command -v scrot &> /dev/null; then
        scrot "screenshots/$filename"
        echo "Screenshot saved: screenshots/$filename"
    else
        echo "No screenshot tool found. Please install: apt install -y gnome-screenshot"
        read -p "Manual screenshot needed for $step_name. Press Enter when done..."
    fi
}

echo "============================================================"
echo "TERRAFORM DEPLOYMENT WITH SCREENSHOT CAPTURE"
echo "============================================================"
echo ""
echo "Screenshots folder created at: ./screenshots"
echo ""

# Step 1: Terraform Init
echo ""
echo "========== STEP 1/10: Terraform Init =========="
terraform init
sleep 2
take_screenshot "Terraform Init" "01-terraform-init.png"
echo ""

# Step 2: Terraform Validate
echo ""
echo "========== STEP 2/10: Terraform Validate =========="
terraform validate
sleep 2
take_screenshot "Terraform Validate" "02-terraform-validate.png"
echo ""

# Step 3: Terraform Plan
echo ""
echo "========== STEP 3/10: Terraform Plan =========="
terraform plan
sleep 2
take_screenshot "Terraform Plan" "03-terraform-plan.png"
echo ""

# Step 4: Terraform Apply
echo ""
echo "========== STEP 4/10: Terraform Apply =========="
echo "Applying infrastructure (this takes 2-3 minutes)..."
echo "yes" | terraform apply
sleep 3
take_screenshot "Terraform Apply with Outputs" "04-terraform-apply.png"
echo ""

# Step 5: Get Public IP and show it
echo ""
echo "========== STEP 5/10: Get Nginx URL =========="
NGINX_URL=$(terraform output -raw instance_public_ip 2>/dev/null)
if [ -z "$NGINX_URL" ]; then
    echo "ERROR: Could not get public IP"
else
    echo "Nginx URL: http://$NGINX_URL"
    echo ""
    echo "Opening Nginx in browser..."
    if command -v xdg-open &> /dev/null; then
        xdg-open "http://$NGINX_URL" &
    fi
    sleep 5
    take_screenshot "Nginx Welcome Page in Browser" "05-nginx-browser.png"
fi
echo ""

# Step 6: AWS Console
echo ""
echo "========== STEP 6/10: AWS Console Verification =========="
echo "Go to: https://console.aws.amazon.com/ec2/"
echo "Look for instance: terraform-nginx-server"
if command -v xdg-open &> /dev/null; then
    xdg-open "https://console.aws.amazon.com/ec2/" &
fi
sleep 5
echo "Take screenshot of running instance in AWS Console"
take_screenshot "AWS Console - EC2 Instance" "06-aws-console.png"
echo ""

# Step 7: Terraform State List
echo ""
echo "========== STEP 7/10: Terraform State List =========="
terraform state list
sleep 2
take_screenshot "Terraform State List" "07-terraform-state-list.png"
echo ""

# Step 8: Terraform Output
echo ""
echo "========== STEP 8/10: Terraform Output =========="
terraform output
sleep 2
take_screenshot "Terraform Output (All Values)" "08-terraform-output.png"
echo ""

# Step 9: Terraform Destroy
echo ""
echo "========== STEP 9/10: Terraform Destroy =========="
echo "Destroying infrastructure (this takes 1-2 minutes)..."
echo "yes" | terraform destroy
sleep 3
take_screenshot "Terraform Destroy Complete" "09-terraform-destroy.png"
echo ""

# Step 10: Verify Cleanup
echo ""
echo "========== STEP 10/10: Verify Cleanup =========="
terraform state list
sleep 2
take_screenshot "Terraform State List - Empty (Cleanup Verified)" "10-terraform-cleanup.png"
echo ""

# Summary
echo "============================================================"
echo "ALL SCREENSHOTS CAPTURED!"
echo "============================================================"
echo ""
echo "Screenshots saved in ./screenshots/ folder:"
ls -lh screenshots/ | grep -E "\.png$"
echo ""
echo "Screenshot files:"
ls -1 screenshots/*.png 2>/dev/null || echo "No PNG files found"
echo ""
echo "Next steps:"
echo "1. Review all screenshots in screenshots/ folder"
echo "2. If any screenshot is missing, take manually with: gnome-screenshot"
echo "3. Run: git add screenshots/"
echo "4. Run: git commit -m 'Add deployment screenshots as proof'"
echo "5. Run: git push"
echo ""

