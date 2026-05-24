# This is a post-deployment script that automates some network configuration work for new Ubuntu Server instances deployed by cloning my Ubuntu 26.04 template

#!/bin/bash

read -p "Enter hostname: " hostname
read -p "Enter static IP: " ip

# Set hostname
sudo hostnamectl hostname $hostname

# Remove default netplan config if exists and set static IP
DEFAULT_NETPLAN="/etc/netplan/00-installer-config.yaml"

if [ -f "$DEFAULT_NETPLAN" ]; then
    sudo rm $DEFAULT_NETPLAN
fi

sudo tee /etc/netplan/99_config.yaml > /dev/null << EOF
network:
  version: 2
  renderer: networkd
  ethernets:
    ens18:
      dhcp4: no
      addresses:
        - ${ip}
      routes:
        - to: default
          via: 192.168.127.1
      nameservers:
        search: [cooklan.local]
        addresses: [192.168.127.8, 192.168.127.1, 1.1.1.1]
EOF

sudo chmod g-r,o-r /etc/netplan/99_config.yaml
sudo netplan apply

# Create ssh host keys and restart ssh service
sudo ssh-keygen -A
sudo systemctl restart ssh

# Display new configurations & ssh status
ip -c a s ens18 | grep inet | grep -v inet6
echo -e
echo "SSH status:"
sudo systemctl status ssh | grep Active

# Create new shell instance so new hostname is visible in prompt
exec bash