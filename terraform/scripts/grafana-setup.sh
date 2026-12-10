#!/bin/bash
# Painel DevSecOps (Grafana) - executado como user_data no primeiro boot da EC2 grafana.
# Baixa o repositorio publico e sobe dashboard/docker-compose.yml.
set -euxo pipefail

REPO_URL="${repo_url}"
GIT_REF="${git_ref}"
APP_DIR=/opt/wineflow

apt-get update
apt-get install -y docker.io docker-compose-v2 git
systemctl enable --now docker

git clone --depth 1 --branch "$GIT_REF" "$REPO_URL" "$APP_DIR"

# Porta 3000 aberta em todas as interfaces; quem pode chegar nela e o security group.
echo "GRAFANA_BIND=0.0.0.0" > "$APP_DIR/dashboard/.env"
docker compose --project-directory "$APP_DIR/dashboard" up -d

# A cada 5 minutos puxa mudancas do painel; o Grafana recarrega o JSON sozinho.
cat > /etc/cron.d/wineflow-dashboard <<EOF
*/5 * * * * root git -C $APP_DIR pull --ff-only -q && docker compose --project-directory $APP_DIR/dashboard up -d >/dev/null 2>&1
EOF

echo "Grafana no ar na porta 3000"
