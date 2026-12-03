# Automated Server Update and Web Server Installation Script

## Project Overview

This project automates the process of updating multiple remote Ubuntu servers and installing Apache2 and Nginx web servers using a Bash shell script.

The script uses SSH (Secure Shell) to connect to remote servers, execute system updates, install the required web server packages, configure both services, and verify that they are running successfully.

The main objective is to simplify server administration, reduce repetitive manual tasks, improve deployment consistency, and minimise human errors.

## Project Objectives

- **Efficiency:** Automate system updates across multiple remote servers.
- **Automation:** Use SSH to execute commands remotely without manually logging into each server.
- **Uniformity:** Ensure Apache2 and Nginx are installed and configured consistently across all servers.
- **Ease of Use:** Allow users to specify server IP addresses or hostnames as command-line arguments.
- **Error Handling:** Identify connection failures, installation errors, and service configuration problems.
- **Logging:** Record deployment activities and results for troubleshooting and auditing.

## Technologies Used

| Technology | Purpose |
|---|---|
| Bash Shell Scripting | Automation and command execution |
| SSH | Secure remote server access |
| Ubuntu Linux | Remote operating system |
| APT | Package management and system updates |
| Apache2 | Web server installation |
| Nginx | Web server and reverse proxy |
| systemd | Managing and monitoring services |

## Project Structure

```text
server-automation/
│
├── server_update.sh
│
├── README.md
│
└── server_update_YYYYMMDD_HHMMSS.log
```

### File Description

- `server_update.sh` – Main automation script responsible for connecting to remote servers, updating packages, installing Apache2 and Nginx, configuring services, and checking deployment status.
- `README.md` – Project documentation containing setup instructions and usage information.
- `server_update_*.log` – Automatically generated log files containing execution details and deployment results.

## Prerequisites

Before running the script, ensure the following requirements are met:

1. A Linux administration machine with Bash installed.
2. Five remote Ubuntu servers (or another number of servers as required).
3. SSH client installed on the administration machine.
4. Network connectivity between the administration machine and remote servers.
5. SSH key-based authentication configured.
6. A remote user account with appropriate `sudo` privileges.
7. Internet access on remote servers to download packages.

### Supported Operating Systems

The script is designed for Ubuntu servers using the APT package manager.

## SSH Key Configuration

SSH key-based authentication allows the script to access remote servers securely without requiring an interactive SSH password prompt.

### Step 1: Generate an SSH key pair

Run the following command on your administration machine:

```bash
ssh-keygen -t ed25519 -C "server-automation"
```

### Step 2: Copy the public key to each remote server

```bash
ssh-copy-id ubuntu@192.168.56.11
ssh-copy-id ubuntu@192.168.56.12
ssh-copy-id ubuntu@192.168.56.13
ssh-copy-id ubuntu@192.168.56.14
ssh-copy-id ubuntu@192.168.56.15
```

Replace the IP addresses and username with your actual server details.

### Step 3: Test SSH connectivity

```bash
ssh ubuntu@192.168.56.11
```

If the connection is successful without an SSH password prompt, key-based authentication is working.

Note: The remote account must also have non-interactive sudo permissions because the automation script uses `sudo -n`.

![Screenhsot-1](Screenshot-1.png)

## Installation Instructions

### Step 1: Clone the repository

If the project is hosted on GitHub:

```bash
git clone REPOSITORY-URL
```

Navigate into the project directory:

```bash
cd server-automation
```

### Step 2: Make the script executable

```bash
chmod +x server_update.sh
```

### Step 3: Verify the script

Check the Bash syntax before execution:

```bash
bash -n server_update.sh
```

If no errors are displayed, the script has passed the Bash syntax check.

## How to Run the Script

The script accepts remote server IP addresses or hostnames as command-line arguments.

### General Syntax

```bash
./server_update.sh user@server1 user@server2 user@server3
```

### Example: Deploy to Five Ubuntu Servers

```bash
./server_update.sh \
ubuntu@192.168.56.11 \
ubuntu@192.168.56.12 \
ubuntu@192.168.56.13 \
ubuntu@192.168.56.14 \
ubuntu@192.168.56.15
```

The script will process each server individually.

It can also be used with DNS hostnames:

```bash
./server_update.sh \
ubuntu@webserver1.example.com \
ubuntu@webserver2.example.com \
ubuntu@webserver3.example.com \
ubuntu@webserver4.example.com \
ubuntu@webserver5.example.com
```

The script is not restricted to five servers; users can provide any number of server arguments.

## Script Execution Workflow

The automation script performs the following operations:

1. **Check Requirements:** Verifies that SSH is installed and that server arguments have been provided.
2. **Establish SSH Connection:** Connects to each remote Ubuntu server using SSH key-based authentication.
3. **Verify Operating System:** Checks whether the remote server is running Ubuntu.
4. **Update Package Lists:** Executes `apt-get update` to refresh available package information.
5. **Upgrade Packages:** Installs available system package upgrades.
6. **Install Apache2 and Nginx:** Installs both web server packages using APT.
7. **Configure Apache2:** Configures Apache2 to listen on port 8080.
8. **Configure Nginx:** Configures Nginx to listen on port 80 and forward requests to Apache2.
9. **Validate Configuration:** Runs configuration tests for Apache2 and Nginx.
10. **Start Services:** Enables and restarts both services using systemd.
11. **Verify Services:** Checks that Apache2 and Nginx are running.
12. **Generate Deployment Summary:** Reports successful and failed servers.

## Web Server Configuration

Apache2 and Nginx both use port 80 by default. Running them simultaneously on the same server and port would cause a port conflict.

To avoid this issue, the script uses the following configuration:

| Web Server | Port | Function |
|---|---:|---|
| Nginx | 80 | Receives incoming HTTP requests |
| Apache2 | 8080 | Processes requests forwarded by Nginx |

### Request Flow

```text
       Client Browser
              |
              |
         HTTP Port 80
              |
              v
        Nginx Server
         (Port 80)
              |
              |
       Reverse Proxy
              |
              v
       Apache2 Server
         (Port 8080)
              |
              v
         HTTP Response
```

This configuration allows both web servers to operate simultaneously without competing for the same listening port.

## Error Handling

The script includes error-handling mechanisms to identify and report problems during execution.

| Potential Error | Handling Mechanism |
|---|---|
| SSH client not installed | Displays an error and exits |
| No server arguments provided | Displays usage instructions |
| SSH connection failure | Marks the server as failed and continues |
| Unsupported operating system | Stops deployment on that server |
| Package update failure | Stops deployment on that server |
| Package installation failure | Reports deployment failure |
| Apache2 configuration failure | Prevents successful deployment |
| Nginx configuration failure | Prevents successful deployment |
| Service startup failure | Marks the server as failed |

The script also uses a logging function to record execution activities and deployment results.

## Logging

A separate log file is automatically created for every script execution.

Example:

```text
server_update_20261203_103000.log
```

To view the log file:

```bash
cat server_update_20261203_103000.log
```

To monitor log output:

```bash
tail -f server_update_20261203_103000.log
```

The log records timestamps, server deployment activities, successful installations, failed deployments, and the final summary.

## Testing and Verification

After executing the script, perform the following checks on each remote server.

### 1. Verify Apache2 Installation

```bash
apache2 -v
```

### 2. Verify Nginx Installation

```bash
nginx -v
```

### 3. Check Apache2 Service Status

```bash
sudo systemctl status apache2
```

### 4. Check Nginx Service Status

```bash
sudo systemctl status nginx
```

Both services should display:

```text
Active: active (running)
```

### 5. Verify Listening Ports

```bash
sudo ss -tlnp | grep -E ':80|:8080'
```

Expected configuration:

- Nginx listening on port 80.
- Apache2 listening on port 8080.
  
![Screenshot-2](Screenshot-2.png)

### 6. Test the Web Server

From the administration machine, execute:

```bash
curl -I http://192.168.56.11
```

A successful response should normally return:

```text
HTTP/1.1 200 OK
```

Repeat these tests for all remote servers.

![Screenshot-3](Screenshot-3.png)

## Troubleshooting

| Problem | Possible Solution |
|---|---|
| Permission denied (publickey) | Verify SSH key configuration and remote username. |
| SSH connection timed out | Check network connectivity, firewall settings, and SSH availability. |
| Sudo password required | Configure appropriate non-interactive sudo permissions. |
| Unable to locate package | Check APT repositories and internet connectivity. |
| Address already in use | Check whether another process is using ports 80 or 8080. |
| Apache2 fails to start | Run `sudo apache2ctl configtest`. |
| Nginx fails to start | Run `sudo nginx -t`. |
| Web server not accessible | Check firewall rules and service status. |

## Security Considerations

- Use SSH key-based authentication instead of password-based automation.
- Protect private SSH keys and never commit them to GitHub.
- Use dedicated automation accounts where possible.
- Apply the principle of least privilege when configuring sudo permissions.
- Keep remote servers updated with security patches.
- Restrict unnecessary network access.
- Avoid exposing Apache2 port 8080 publicly when it is only intended for local proxy traffic.
- Review deployment logs regularly.

## Future Improvements

Possible enhancements include:

- Parallel deployment to multiple servers to reduce execution time.
- Email notifications after successful or failed deployments.
- Automatic backup and rollback functionality.
- Support for additional Linux distributions.
- Server health monitoring and reporting.
- Automated firewall configuration.
- Integration with configuration management tools such as Ansible.
- Improved deployment reporting.

## Project Goals and Achievements

| Project Goal | Implementation |
|---|---|
| Efficiency | Automates updates across multiple remote servers. |
| Automation | Uses SSH to execute remote commands. |
| Uniformity | Installs and configures Apache2 and Nginx consistently. |
| Ease of Use | Accepts server addresses as command-line arguments. |
| Error Handling | Detects and reports deployment failures. |
| Documentation | Provides setup, execution, testing, and troubleshooting instructions. |

## Conclusion

The Automated Server Update and Web Server Installation Script demonstrates how Bash scripting and SSH can be used to automate routine server administration tasks.

By automating package updates and installing Apache2 and Nginx across multiple Ubuntu servers, the project reduces manual effort, improves configuration consistency, and simplifies server maintenance.

The implementation also demonstrates important system administration concepts, including remote access, package management, service configuration, reverse proxy setup, error handling, and logging.

Overall, this project provides a foundation for more advanced server deployment and infrastructure automation solutions.

**Project:** Automated Server Update and Web Server Installation Script  
**Platform:** Ubuntu Linux  
**Language:** Bash  
**Remote Access:** SSH  
**Web Servers:** Apache2 and Nginx