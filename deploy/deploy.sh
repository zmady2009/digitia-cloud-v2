#!/bin/bash
# ============================================================
# DIGITIA.CLOUD - Script de déploiement Astro v2
# Usage: bash deploy.sh
# ============================================================
set -euo pipefail

# === CONFIGURATION ===
SSH_HOST="root@168.231.127.144"
SSH_USER="digitia"  # Propriétaire des fichiers (Webuzo)
REMOTE_ROOT="/home/digitia/public_html"
LOCAL_DIST="/root/digitia-v2/dist"
LOCAL_DEPLOY="/root/digitia-v2/deploy"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_DIR="/home/digitia/backups/deploy-${TIMESTAMP}"

echo "🚀 DIGITIA.CLOUD - Déploiement Astro v2"
echo "========================================="
echo "Timestamp: ${TIMESTAMP}"
echo ""

# === ÉTAPE 1 : Build production ===
echo "📦 Étape 1/6 : Build Astro..."
cd /root/digitia-v2 && npm run build
echo "✅ Build terminé"
echo ""

# === ÉTAPE 2 : Backup des fichiers WordPress sur le VPS ===
echo "💾 Étape 2/6 : Backup WordPress..."
ssh "${SSH_HOST}" "mkdir -p ${BACKUP_DIR} && \
    cp -a ${REMOTE_ROOT}/wp-config.php ${BACKUP_DIR}/ && \
    cp -a ${REMOTE_ROOT}/wp-content ${BACKUP_DIR}/ && \
    cp -a ${REMOTE_ROOT}/wp-admin ${BACKUP_DIR}/ && \
    cp -a ${REMOTE_ROOT}/wp-includes ${BACKUP_DIR}/ 2>/dev/null || true && \
    cp ${REMOTE_ROOT}/.htaccess ${BACKUP_DIR}/htaccess-backup 2>/dev/null || true && \
    cp ${REMOTE_ROOT}/index.php ${BACKUP_DIR}/index-wordpress.php 2>/dev/null || true && \
    cp ${REMOTE_ROOT}/wp-*.php ${BACKUP_DIR}/ 2>/dev/null || true && \
    echo 'Backup OK'"
echo "✅ Backup créé dans ${BACKUP_DIR}"
echo ""

# === ÉTAPE 3 : Déploiement des fichiers statiques ===
echo "📤 Étape 3/6 : Upload des fichiers Astro..."
# rsync : on écrase tout SAUF wp-*
rsync -avz --delete \
    --exclude='wp-admin' \
    --exclude='wp-includes' \
    --exclude='wp-content' \
    --exclude='wp-config.php' \
    --exclude='wp-*.php' \
    --exclude='xmlrpc.php' \
    --exclude='n8n/' \
    --exclude='rag/' \
    --exclude='dev/' \
    --exclude='traiter-contact.php' \
    --exclude='error_log' \
    --exclude='license.txt' \
    --exclude='readme.html' \
    "${LOCAL_DIST}/" "${SSH_HOST}:${REMOTE_ROOT}/"
echo "✅ Fichiers statiques uploadés"
echo ""

# === ÉTAPE 4 : Nouveau .htaccess (hybride Astro + WordPress admin) ===
echo "🔧 Étape 4/6 : Configuration .htaccess..."
scp "${LOCAL_DEPLOY}/.htaccess" "${SSH_HOST}:${REMOTE_ROOT}/.htaccess"
echo "✅ .htaccess installé"
echo ""

# === ÉTAPE 5 : Permissions ===
echo "🔐 Étape 5/6 : Correction des permissions..."
ssh "${SSH_HOST}" "\
    chown -R ${SSH_USER}:${SSH_USER} ${REMOTE_ROOT} && \
    chmod 644 ${REMOTE_ROOT}/.htaccess && \
    find ${REMOTE_ROOT} -type d -exec chmod 755 {} \; && \
    find ${REMOTE_ROOT} -type f -exec chmod 644 {} \; && \
    chmod 600 ${REMOTE_ROOT}/wp-config.php && \
    echo 'Permissions OK'"
echo "✅ Permissions corrigées"
echo ""

# === ÉTAPE 6 : Tests rapides ===
echo "🧪 Étape 6/6 : Tests..."
echo "Page d'accueil :"
curl -s -o /dev/null -w "  HTTP %{http_code} - %{size_download} bytes\n" https://digitia.cloud/fr/
echo "Page contact :"
curl -s -o /dev/null -w "  HTTP %{http_code} - %{size_download} bytes\n" https://digitia.cloud/fr/contact/
echo "Blog :"
curl -s -o /dev/null -w "  HTTP %{http_code} - %{size_download} bytes\n" https://digitia.cloud/fr/blog/
echo "Article blog :"
curl -s -o /dev/null -w "  HTTP %{http_code} - %{size_download} bytes\n" https://digitia.cloud/fr/blog/ia-qhse-pme-africaines/
echo "English :"
curl -s -o /dev/null -w "  HTTP %{http_code} - %{size_download} bytes\n" https://digitia.cloud/en/
echo "Sitemap :"
curl -s -o /dev/null -w "  HTTP %{http_code} - %{size_download} bytes\n" https://digitia.cloud/sitemap-index.xml
echo "404 :"
curl -s -o /dev/null -w "  HTTP %{http_code} - %{size_download} bytes\n" https://digitia.cloud/fr/page-inexistante
echo ""

echo "========================================="
echo "✅ DÉPLOIEMENT TERMINÉ !"
echo "🌐 https://digitia.cloud"
echo ""
echo "⚠️  WordPress admin toujours accessible : https://digitia.cloud/wp-admin/"
echo "📦 Backup WordPress : ${BACKUP_DIR}"
echo "🔄 Rollback : cp -a ${BACKUP_DIR}/* ${REMOTE_ROOT}/"
