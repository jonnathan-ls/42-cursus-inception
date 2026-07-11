#!/bin/bash

set -e

FTP_USER="${FTP_USER:-ftpuser}"
FTP_PASSWORD="$(cat /run/secrets/credentials)"
FTP_ROOT="${FTP_ROOT:-/var/www/html}"

if ! id "${FTP_USER}" >/dev/null 2>&1; then
	useradd -d "${FTP_ROOT}" -s /usr/sbin/nologin "${FTP_USER}"
fi

if ! grep -qx "/usr/sbin/nologin" /etc/shells; then
	echo "/usr/sbin/nologin" >> /etc/shells
fi

echo "${FTP_USER}:${FTP_PASSWORD}" | chpasswd

mkdir -p /var/run/vsftpd/empty "${FTP_ROOT}"
chown -R "${FTP_USER}:${FTP_USER}" "${FTP_ROOT}"
chmod -R 755 "${FTP_ROOT}"

exec /usr/sbin/vsftpd /etc/vsftpd.conf
