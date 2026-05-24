FROM alpine:3.22.2

RUN apk add --update-cache --no-cache bash mongodb-tools postgresql-client aws-cli gzip pigz tar

# Crear directorio de trabajo
WORKDIR /backup

# Copiar script principal
COPY backup.sh /usr/local/bin/backup.sh
RUN chmod +x /usr/local/bin/backup.sh

ENTRYPOINT ["/usr/local/bin/backup.sh"]
