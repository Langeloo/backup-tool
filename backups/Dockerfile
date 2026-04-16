FROM alpine:3.22.2

RUN apk add --no-cache bash mongodb-tools postgresql14-client aws-cli gzip tar

# Crear directorio de trabajo
WORKDIR /backup

# Copiar script principal
COPY backup.sh /usr/local/bin/backup.sh
RUN chmod +x /usr/local/bin/backup.sh

ENTRYPOINT ["/usr/local/bin/backup.sh"]
