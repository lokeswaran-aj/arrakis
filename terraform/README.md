# Arrakis Sandbox Terraform Deployment for GCP

This Terraform configuration deploys the Arrakis sandbox environment on Google Cloud Platform (GCP). It creates a VM with nested virtualization support, proper firewall rules, and automatically installs and configures Arrakis.

## Architecture

The deployment creates:

- **GCE VM Instance** with nested virtualization enabled
- **Firewall Rules** allowing access to ports 3000-5000 (VNC) and 7000 (REST API)
- **Service Account** with appropriate permissions
- **Startup Script** that automatically installs and configures Arrakis
- **Systemd Service** for the Arrakis REST server

## Prerequisites

1. **GCP Account** with billing enabled
2. **Terraform** installed (>= 1.0)
3. **Google Cloud SDK** installed and configured
4. **Project with required APIs enabled**:
   ```bash
   gcloud services enable compute.googleapis.com
   gcloud services enable iam.googleapis.com
   ```

## Quick Start

### 1. Authentication

Authenticate with GCP:

```bash
gcloud auth login
gcloud auth application-default login
```

### 2. Configure Variables

Copy the example variables file and customize it:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and set your project ID:

```hcl
project_id = "your-gcp-project-id"
region     = "us-central1"
zone       = "us-central1-a"
vm_name    = "arrakis-sandbox"
```

### 3. Deploy

Initialize and apply Terraform:

```bash
terraform init
terraform plan
terraform apply
```

### 4. Access Your Deployment

After deployment, Terraform will output connection information:

```bash
terraform output connection_info
```

## Configuration Options

### Variables

| Variable         | Description                    | Default               | Required |
| ---------------- | ------------------------------ | --------------------- | -------- |
| `project_id`     | GCP project ID                 | -                     | Yes      |
| `region`         | GCP region                     | `us-central1`         | No       |
| `zone`           | GCP zone                       | `us-central1-a`       | No       |
| `vm_name`        | VM instance name               | `arrakis-sandbox`     | No       |
| `machine_type`   | GCE machine type               | `n1-standard-1`       | No       |
| `boot_disk_size` | Boot disk size (GB)            | `20`                  | No       |
| `network_tag`    | Network tag for firewall rules | `allow-ingress-ports` | No       |

### Machine Types

The following machine types support nested virtualization:

- `n1-standard-1` (1 vCPU, 3.75 GB RAM) - **Default**
- `n1-standard-2` (2 vCPUs, 7.5 GB RAM)
- `n1-standard-4` (4 vCPUs, 15 GB RAM)
- `n2-standard-2` (2 vCPUs, 8 GB RAM)
- `n2-standard-4` (4 vCPUs, 16 GB RAM)

## Usage

### Accessing the VM

SSH into the VM:

```bash
# Using the output from terraform
terraform output ssh_command

# Or manually
gcloud compute ssh arrakis-sandbox-vm --zone=us-central1-a --project=your-project-id
```

### Using Arrakis

Once the VM is running, Arrakis will be automatically installed and started. You can:

1. **Check the service status**:

   ```bash
   sudo systemctl status arrakis-restserver
   ```

2. **Use the CLI client**:

   ```bash
   cd /home/arrakis/arrakis-prebuilt
   ./arrakis-client start -n my-sandbox
   ./arrakis-client list-all
   ```

3. **Use the Python SDK**:

   ```bash
   pip install py-arrakis
   ```

   ```python
   from py_arrakis import SandboxManager

   # Use the external IP from terraform output
   external_ip = "YOUR_VM_EXTERNAL_IP"
   sandbox_manager = SandboxManager(f'http://{external_ip}:7000')

   with sandbox_manager.start_sandbox('test-sandbox') as sb:
       result = sb.run_cmd('echo "Hello from Arrakis!"')
       print(result)
   ```

4. **Access sandbox GUIs**:
   Sandboxes provide VNC access on ports 3000-5000. Use any VNC client to connect.

### REST API Access

The Arrakis REST server is available at:

```
http://YOUR_VM_EXTERNAL_IP:7000
```

You can get the external IP from:

```bash
terraform output vm_external_ip
```

## Monitoring and Troubleshooting

### Service Logs

View Arrakis service logs:

```bash
sudo journalctl -u arrakis-restserver -f
```

### Setup Logs

Check the startup script logs:

```bash
sudo cat /var/log/arrakis-setup.log
```

### Health Check

Run the built-in health check:

```bash
sudo -u arrakis /home/arrakis/health-check.sh
```

### Common Issues

1. **Nested virtualization not enabled**:

   - Error: `/dev/kvm not found`
   - Solution: Ensure the VM was created with nested virtualization support

2. **Service not starting**:

   - Check logs: `sudo journalctl -u arrakis-restserver`
   - Restart: `sudo systemctl restart arrakis-restserver`

3. **Firewall blocking access**:
   - Check GCP firewall rules in the console
   - Verify local firewall: `sudo ufw status`

## Security Considerations

### Network Security

By default, the firewall rules allow access from anywhere (`0.0.0.0/0`). For production use, restrict access:

```hcl
# In terraform.tfvars
allowed_cidrs = ["YOUR_IP_RANGE/32"]
```

### Access Control

Configure user access through Google Cloud IAM:

```hcl
# In terraform.tfvars
login_user_groups  = ["developers@yourcompany.com"]
login_admin_groups = ["admins@yourcompany.com"]
```

## Cost Optimization

### Machine Types

- Use `n1-standard-1` for light workloads (default)
- Use `n1-standard-2` or higher for heavier workloads

### Disk Types

- `pd-standard`: Cheapest option (default)
- `pd-balanced`: Better performance/cost ratio
- `pd-ssd`: Highest performance, highest cost

### Preemptible Instances

For development/testing, consider using preemptible instances to reduce costs.

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

## Advanced Configuration

### Custom Startup Script

You can modify `startup-script.sh` to customize the installation process.

### Multiple Environments

Use Terraform workspaces for multiple environments:

```bash
terraform workspace new staging
terraform workspace new production
terraform workspace select staging
```

### State Management

For production use, configure remote state storage:

```hcl
terraform {
  backend "gcs" {
    bucket = "your-terraform-state-bucket"
    prefix = "arrakis/terraform.tfstate"
  }
}
```

## Support

For issues with:

- **Terraform deployment**: Check this README and Terraform documentation
- **Arrakis functionality**: Visit the [Arrakis GitHub repository](https://github.com/abshkbh/arrakis)
- **GCP resources**: Consult the [Google Cloud documentation](https://cloud.google.com/docs)

## License

This Terraform configuration is provided under the same license as the Arrakis project.
