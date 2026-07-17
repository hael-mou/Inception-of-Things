#!/usr/bin/env bash
set -e

export INSTALL_K3S_VERSION="v1.36.2+k3s1"

apt-get update
apt-get install -y curl

echo "Installing k3s control plane ..."

curl -sfL https://get.k3s.io | \
INSTALL_K3S_EXEC="server \
  --write-kubeconfig-mode 644 \
  --advertise-address=${NODE_PRIVATE_IP} \
  --node-ip=${NODE_PRIVATE_IP}" \
K3S_TOKEN="${K3S_TOKEN}" \
sh -

echo "Setting up aliases..."

echo "alias k='kubectl'" >> /home/vagrant/.bashrc

unset K3S_TOKEN