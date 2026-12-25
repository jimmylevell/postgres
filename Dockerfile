###############################################################################################
###############################################################################################
# levell postgres - BASE
###############################################################################################
###############################################################################################
# The production data volume (postgresdata19) is a PG19 cluster. Do not bump the
# major version without a dump and restore into a new volume, see README.md.
FROM postgres:19-bookworm AS levell-postgres-base

RUN mkdir -p /docker

# update the image
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        vim \
        net-tools \
        dos2unix \
        postgresql-19-pgvector \
    && echo "en_US.UTF-8 UTF-8" >> /etc/locale.gen \
    && locale-gen \
    && rm -rf /var/lib/apt/lists/*

###############################################################################################
# levell postgres - PRODUCTION
###############################################################################################
FROM levell-postgres-base AS levell-postgres-deploy

COPY docker/entrypoint_postgres.sh /docker-entrypoint-initdb.d/
RUN chmod +x /docker-entrypoint-initdb.d/entrypoint_postgres.sh
RUN dos2unix /docker-entrypoint-initdb.d/entrypoint_postgres.sh

EXPOSE 5432

###############################################################################################
###############################################################################################
# levell pgadmin - BASE
###############################################################################################
###############################################################################################
FROM dpage/pgadmin4:9.20 AS levell-pgadmin-base

USER root
RUN mkdir -p /docker

# update the image
RUN apk update
RUN apk add vim
RUN apk add net-tools
RUN apk add dos2unix

###############################################################################################
# levell pgadmin - PRODUCTION
###############################################################################################
FROM levell-pgadmin-base AS levell-pgadmin-deploy

COPY docker/entrypoint_pgadmin.sh /docker/entrypoint.sh
COPY docker/set_env_secrets.sh /docker/

RUN chmod +x /docker/entrypoint.sh
RUN dos2unix /docker/entrypoint.sh

RUN chmod +x /docker/set_env_secrets.sh
RUN dos2unix /docker/set_env_secrets.sh

USER pgadmin

EXPOSE 80 443
ENTRYPOINT [ "/docker/entrypoint.sh" ]
