
#!/usr/bin/env bash
set -e

echo "change current directory..."
cd /vagrant

if [ -f config/.env ]; then
    echo "loading .env file..."
    export $(cat config/.env | xargs)
fi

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

echo "Install ArgoCD..."
sudo kubectl create ns argocd --dry-run=client -o yaml | sudo kubectl apply -f -
sudo kubectl apply -n argocd -f config/argocd
sudo kubectl wait --for=condition=Available deploy --all --timeout=600s -n argocd || echo "Some pod may not be ready yet"

echo "get admin password..."
sudo kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d > config/pass

echo "install helm..."
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# default values of gitea
GITEA_PROTOCOL="${GITEA_PROTOCOL:-http}"
GITEA_ORIGIN="${GITEA_ORIGIN:-192.168.56.115}"
GITEA_URL="${GITEA_PROTOCOL}://${GITEA_ORIGIN}"
GITEA_USERNAME="${GITEA_ADMIN_USERNAME:-gitea}"
GITEA_PASSWORD="${GITEA_ADMIN_PASSWORD:-ChangeMe123}"
GITEA_EMAIL="${GITEA_ADMIN_EMAIL:-admin@example.com}"
GITEA_DB_USERNAME="${GITEA_DB_USERNAME:-gitea}"
GITEA_DB_PASSWORD="${GITEA_DB_PASSWORD:-giteaPass123}"

echo "install gitea..."
sudo helm repo add gitea https://dl.gitea.com/charts/
sudo helm repo update
sudo helm upgrade --install gitea gitea/gitea \
    -n gitea \
    --create-namespace \
    -f config/gitea/values.yaml \
    --set-string gitea.admin.username="${GITEA_USERNAME}" \
    --set-string gitea.admin.password="${GITEA_PASSWORD}" \
    --set-string gitea.admin.email="${GITEA_EMAIL}" \
    --set-string postgresql.auth.username="${GITEA_DB_USERNAME}" \
    --set-string postgresql.auth.password="${GITEA_DB_PASSWORD}"
sudo kubectl wait --for=condition=Available deploy --all --timeout=600s -n gitea || echo "Some pod may not be ready yet"
while ! curl -fsS "${GITEA_URL}" > /dev/null; do
    echo "Waiting for Gitea to be ready..."
    sleep 5
done

echo "create a repository for wil project..."
curl -fsS \
    -u "${GITEA_USERNAME}:${GITEA_PASSWORD}" \
    -H "Content-Type: application/json" \
    -X POST \
    "${GITEA_URL}/api/v1/user/repos" \
    -d "{
        \"name\": \"wil-project\",
        \"description\": \"project to test argocd with local gitea\",
        \"private\": false,
        \"auto_init\": false
    }" > /dev/null


echo "pripare the local project..."
git clone "${GITEA_URL}/gitea/wil-project.git" /tmp/wil-project
cp -r config/wil-project/manifests /tmp/wil-project/manifests

echo "push the project to gitea..."
cd /tmp/wil-project
git remote set-url origin "${GITEA_PROTOCOL}://${GITEA_USERNAME}:${GITEA_PASSWORD}@${GITEA_ORIGIN}/gitea/wil-project.git"
git add .
git commit -m "Will project v1" > /dev/null
git push origin main

echo "clean the local workspace..."
cd /vagrant
rm -rf /tmp/wil-project

echo "deploying test project..."
sudo kubectl create ns dev --dry-run=client -o yaml | sudo kubectl apply -f -
sudo kubectl apply -f config/wil-project/argcd-app.yaml


echo "all setup done..."