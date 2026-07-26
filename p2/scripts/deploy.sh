
#!/usr/bin/env bash
set -e
CONTROL_PLANE_PRIVATE_IP=$1
APPS=("app1" "app2" "app3")

echo "Waiting for the control plane to be ready..."

until curl -k https://${CONTROL_PLANE_PRIVATE_IP}:6443/ping >/dev/null 2>&1; do
    sleep 2
done

echo "Deploying the application..."

for app in "${APPS[@]}"; do
    echo "--------------------------------"
    echo "Deploying $app"
    echo "--------------------------------"

    vagrant ssh hael-mouS -c "
        kubectl apply -f /vagrant/config/$app/
    "

done