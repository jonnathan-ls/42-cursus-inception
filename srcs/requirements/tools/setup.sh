#!/bin/bash

DOMAIN="${USER}.42.fr"
HOSTS_LINE="127.0.0.1 ${DOMAIN}"
SECRETS_DIR="./secrets"

ensure_secret_file() {
    local file_path="$1"
    local prompt_message="$2"
    local secret_value

    if [ -s "${file_path}" ]; then
        return 0
    fi

    mkdir -p "${SECRETS_DIR}"

    while true; do
        read -r -s -p "${prompt_message}: " secret_value
        printf '\n'

        if [ -n "${secret_value}" ]; then
            printf '%s' "${secret_value}" > "${file_path}"
            chmod 600 "${file_path}"
            return 0
        fi

        echo "A senha não pode estar vazia. Tente novamente."
    done
}

ensure_secret_files() {
    ensure_secret_file "${SECRETS_DIR}/db_password.txt" "Digite a senha do banco de dados"
    ensure_secret_file "${SECRETS_DIR}/db_root_password.txt" "Digite a senha root do banco de dados"
    ensure_secret_file "${SECRETS_DIR}/credentials.txt" "Digite a senha das credenciais do WordPress"
}

ensure_secret_files

# Verifica se já existe no /etc/hosts
if grep -q "${DOMAIN}" /etc/hosts; then
    echo "Domínio ${DOMAIN} já configurado em /etc/hosts"
else
    echo "Adicionando ${DOMAIN} ao /etc/hosts..."
    echo "${HOSTS_LINE}" | sudo tee -a /etc/hosts > /dev/null
    if [ $? -eq 0 ]; then
        echo "OK: ${DOMAIN} adicionado com sucesso"
    else
        echo "ERRO: Não foi possível editar /etc/hosts. Execute manualmente:"
        echo "  echo \"${HOSTS_LINE}\" | sudo tee -a /etc/hosts"
        exit 1
    fi
fi