
#!/usr/bin/env bash
set -e

echo "Installing dependencies... "
apt-get update
apt-get  install -y curl

echo "Installing docker..."
curl -fsSL https://get.docker.com | sh -
sudo systemctl enable --now docker.service
sudo systemctl enable --now containerd.service
sudo systemctl start docker

echo "Installing/setup k3d..."
curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
sudo k3d cluster create p3-cluster --port 80:80@loadbalancer --agents 2

echo "Installing kubctl..."
VERSION=$(curl -Ls https://dl.k8s.io/release/stable.txt)
echo "Installing kubectl ${VERSION}..."
echo "os: ${OS}, arch: ${ARCH}"
curl -L -o kubectl "https://dl.k8s.io/release/${VERSION}/bin/${OS}/${ARCH}/kubectl"
chmod +x kubectl
sudo mv ./kubectl /usr/local/bin

echo "change current directory..."
cd /vagrant

echo "Install ArgoCD..."
sudo kubectl create ns argocd --dry-run=client -o yaml | sudo kubectl apply -f -
sudo kubectl apply -n argocd -f config/argocd
sudo kubectl wait --for=condition=Available deploy --all --timeout=600s -n argocd || echo "Some pod may not be ready yet"

echo "get admin password..."
sudo kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d > config/pass

echo "deploying wil project..."
sudo kubectl create ns dev --dry-run=client -o yaml | sudo kubectl apply -f -
sudo kubectl apply -f config/wil-project/argcd-app.yaml

echo "all setup done..."
