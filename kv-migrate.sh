#!/bin/bash

# Variables
SOURCE_VAULT=""
TARGET_VAULT=""

echo "Starting migration from $SOURCE_VAULT to $TARGET_VAULT..."

# -------------------------
# 1. Copy Secrets
# -------------------------
echo "Copying secrets..."
for secret in $(az keyvault secret list --vault-name $SOURCE_VAULT --query "[].id" -o tsv); do
    name=$(basename $secret)
    value=$(az keyvault secret show --vault-name $SOURCE_VAULT --name $name --query "value" -o tsv)
    echo "Migrating secret: $name"
    az keyvault secret set --vault-name $TARGET_VAULT --name $name --value "$value" >/dev/null
done

# -------------------------
# 2. Copy Keys (Backup/Restore)
# -------------------------
echo "Copying keys..."
for key in $(az keyvault key list --vault-name $SOURCE_VAULT --query "[].name" -o tsv); do
    echo "Backing up key: $key"
    az keyvault key backup --vault-name $SOURCE_VAULT --name $key --file "$key-backup.json"
    echo "Restoring key: $key"
    az keyvault key restore --vault-name $TARGET_VAULT --file "$key-backup.json"
    rm "$key-backup.json"
done

# -------------------------
# 3. Copy Certificates (Backup/Restore)
# -------------------------
echo "Copying certificates..."
for cert in $(az keyvault certificate list --vault-name $SOURCE_VAULT --query "[].name" -o tsv); do
    echo "Backing up certificate: $cert"
    az keyvault certificate backup --vault-name $SOURCE_VAULT --name $cert --file "$cert-backup.json"
    echo "Restoring certificate: $cert"
    az keyvault certificate restore --vault-name $TARGET_VAULT --file "$cert-backup.json"
    rm "$cert-backup.json"
done

echo "Migration completed successfully!"
