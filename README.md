# About Postgres   
[![Publish levell portainer docker image](https://github.com/jimmylevell/portainer/actions/workflows/action.yml/badge.svg)](https://github.com/jimmylevell/portainer/actions/workflows/action.yml)

Postgres service (postgres database and pgadmin web interface) of levell.

## Frameworks used
- Postgres
- pgadmin

# Docker image details
## Postgres
Base image: postgres
Exposed ports: 5432
Additional installed resources:
- Troubleshooting: vim, net-tools, dos2unix
- Extension: pgvector (used by AFFiNE). Enable it per database with `CREATE EXTENSION vector;`

## pgadmin
Base image: dpage/pgadmin4
Exposed ports: 80
Additional installed resources:
- Troubleshooting: vim, net-tools, dos2unix

## [postgres-backup](https://github.com/prodrigestivill/docker-postgres-backup-local)
No further customization

### Configuration
Store the secret of the admin user in docker secret
```
printf pgadminpassword | docker secret create pgadmin_password -
```

# Deployment
## General
Service: postgres

Data Path: /home/docker/levell/postgres/

## Postgres
### General
Access URL: none

### Attached Networks
- levell - access to levell services

### Attached volumes
postgresdata19: postgres data (PostgreSQL 19), mounted at /var/lib/postgresql

The volume is external and has to exist before the first deployment:
```
docker volume create postgresdata19
```

### Major version upgrades
A new major version cannot read the data volume of the previous one, and every push to master
deploys to production. Do not merge a major version bump on its own:
1. Dump the cluster with `pg_dumpall` of the new version
2. Create a new volume (e.g. postgresdata20) and reference it in docker-compose.prod.yml
3. Change the base image and the postgresql-XX-pgvector package in the Dockerfile and the image tag in action.yml and docker-compose.prod.yml
4. Stop the applications, take a final dump, deploy and restore the dump
5. Keep the old volume until the new version is verified

### Environment variables
#### Secret for postgres user
POSTGRES_PASSWORD_FILE

## pgadmin
### General
Access URL: postgresinterface.app.levell.ch

### Attached Networks
- traefik-public - access to reverse proxy
- levell - access to levell services

### Attached volumes
None

## postgres backup
### General
Access URL: none

### Attached Networks
- levell - access to levell services

### Attached volumes
postgresdatabackup: postgres data backup

### Environment variables
#### Credential of admin user
PGADMIN_DEFAULT_EMAIL: default admin user for login
PGADMIN_DEFAULT_PASSWORD: password of default admin
