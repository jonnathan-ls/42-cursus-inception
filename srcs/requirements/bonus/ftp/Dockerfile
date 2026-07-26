FROM debian:bookworm

RUN apt-get update && apt-get install -y \
	vsftpd \
	gettext-base \
	&& rm -rf /var/lib/apt/lists/*

COPY conf/vsftpd.conf /etc/vsftpd.conf
COPY tools/init_ftp.sh /usr/local/bin/init_ftp.sh

RUN chmod +x /usr/local/bin/init_ftp.sh

EXPOSE 21 30000-30009

ENTRYPOINT ["/usr/local/bin/init_ftp.sh"]
