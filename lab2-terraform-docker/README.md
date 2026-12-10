# Lab 2 - Terraform + Docker (Notes app)

Paulo Guimaraes

This project creates the Notes app with Terraform and the Docker provider: 2 networks (frontend and backend), 1 volume, 3 images and 3 containers (proxy, app, db).

## Versions
- Terraform 1.17.3
- kreuzwerker/docker 3.9.0
- hashicorp/random 3.9.1
- Docker Desktop on my Mac (instead of the dockerhost VM)

## Variables
- project: name prefix (default notes)
- docker_host: Docker socket, or ssh://ubuntu@192.168.56.20 for the VM
- host_ip: IP where the proxy port is published (default 0.0.0.0)
- proxy_port: port of the proxy, between 1024 and 65535 (default 8080, I use 8088)
- frontend_subnet / backend_subnet: 172.30.1.0/24 and 172.30.2.0/24
- postgres_image / nginx_image: postgres:16-alpine and nginx:1.27-alpine
- app_port, db_name, db_user

The database password is made by random_password, it is not a variable.

## How to run
```
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan -out tfplan
terraform apply tfplan
curl -s localhost:8080/healthz
curl -s localhost:8080/notes
terraform destroy
```

The app folder ../lab-ch4-docker/app must be next to this folder.
Don't commit terraform.tfstate or terraform.tfvars (the password is in the state).
