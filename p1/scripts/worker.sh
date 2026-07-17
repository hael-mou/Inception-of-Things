
#!/usr/bin/env bash
set -eux

export INSTALL_K3S_VERSION="v1.36.2+k3s1"

apt-get update
apt-get install -y curl

echo "Waiting for the control plane to be ready..."

until curl -k https://${CONTROL_PLANE_PRIVATE_IP}:6443/ping >/dev/null 2>&1; do
    sleep 2
done

sleep 5s

echo "Installing k3s worker ..."

curl -sfL https://get.k3s.io | \
K3S_URL="https://${CONTROL_PLANE_PRIVATE_IP}:6443" \
K3S_TOKEN="${K3S_TOKEN}" \
INSTALL_K3S_EXEC="agent --node-ip=${NODE_PRIVATE_IP}" \
sh -

unset K3S_TOKEN