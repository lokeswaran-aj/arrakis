#!/bin/bash
set -euo pipefail

# Minimal startup script for Arrakis VM on GCP
# Following the author's approach - just prepare the environment, install manually later

# Define colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a /var/log/arrakis-setup.log
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a /var/log/arrakis-setup.log
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a /var/log/arrakis-setup.log
}

# Create log file
touch /var/log/arrakis-setup.log
chmod 644 /var/log/arrakis-setup.log

log_info "Starting minimal Arrakis VM preparation on GCP"

# Update system packages
log_info "Updating system packages..."
apt update && apt upgrade -y

# Install essential packages
log_info "Installing essential packages..."
apt install -y \
    curl \
    wget \
    git \
    python3 \
    python3-requests \
    ca-certificates \
    sudo

# Check KVM support (diagnostic only)
log_info "Checking for KVM support..."
if [ ! -c /dev/kvm ]; then
    log_warn "/dev/kvm not found. Attempting to load KVM modules..."
    
    # Try to load KVM modules
    modprobe kvm || log_warn "Failed to load kvm module"
    modprobe kvm_intel || log_warn "Failed to load kvm_intel module"
    modprobe kvm_amd || log_warn "Failed to load kvm_amd module"
    
    # Wait a moment for modules to load
    sleep 5
    
    # Check again
    if [ ! -c /dev/kvm ]; then
        log_warn "/dev/kvm still not found after loading modules."
        
        # Show diagnostic info
        if grep -q vmx /proc/cpuinfo; then
            log_info "CPU supports Intel VT-x (VMX found in /proc/cpuinfo)"
        elif grep -q svm /proc/cpuinfo; then
            log_info "CPU supports AMD-V (SVM found in /proc/cpuinfo)"
        else
            log_warn "No virtualization flags found in /proc/cpuinfo"
        fi
        
        log_info "Loaded KVM modules:"
        lsmod | grep kvm || log_warn "No KVM modules loaded"
        
        log_info "VM will be ready for manual Arrakis installation"
    else
        log_info "KVM support detected after loading modules"
    fi
else
    log_info "KVM support detected"
fi

# Create installation instructions
log_info "Creating installation instructions..."
cat > /home/ubuntu/install-arrakis.sh << 'EOF'
#!/bin/bash
# Manual Arrakis installation script (following author's method)
set -euo pipefail

echo "🚀 Installing Arrakis following the author's method..."

# Change to home directory
cd $HOME

# Download and run the setup script
echo "📥 Downloading Arrakis setup script..."
curl -sSL "https://raw.githubusercontent.com/abshkbh/arrakis/main/setup/setup.sh" | bash

# Verify installation
echo "✅ Verifying installation..."
if [ -d "$HOME/arrakis-prebuilt" ]; then
    echo "✅ Arrakis installation directory found"
    ls -la $HOME/arrakis-prebuilt/
    
    echo ""
    echo "🎉 Installation complete!"
    echo ""
    echo "To start the Arrakis REST server:"
    echo "  cd $HOME/arrakis-prebuilt"
    echo "  sudo ./arrakis-restserver"
    echo ""
    echo "To use the client (in another terminal):"
    echo "  cd $HOME/arrakis-prebuilt"
    echo "  ./arrakis-client"
    echo ""
else
    echo "❌ Arrakis installation directory not found"
    exit 1
fi
EOF

chmod +x /home/ubuntu/install-arrakis.sh
chown ubuntu:ubuntu /home/ubuntu/install-arrakis.sh

# Create post-login message
cat > /etc/motd << 'EOF'
🌟 Arrakis Sandbox VM Ready!

This VM is configured with nested virtualization support.
To install Arrakis, run:
  ./install-arrakis.sh

The VM uses the exact configuration from the author's working setup:
- Machine Type: n1-standard-1
- Ubuntu Image: ubuntu-2204-jammy-v20250128
- Shielded VM: secure-boot disabled, vtpm enabled, integrity monitoring enabled
- Nested Virtualization: enabled

After installation, the REST server will be available on port 7000.
EOF

log_info "VM preparation completed successfully!"
log_info "SSH to the VM and run './install-arrakis.sh' to install Arrakis"

# Create a completion marker
touch /var/log/arrakis-vm-ready
log_info "VM ready marker created at /var/log/arrakis-vm-ready"
