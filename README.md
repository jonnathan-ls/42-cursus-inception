_This project has been created as part of the 42 curriculum by jlacerda._

# Inception

## Descrição

Este é um projeto de administração de sistemas da 42 cujo objetivo é aprofundar o conhecimento em Docker e Docker Compose através da virtualização de múltiplos serviços dentro de containers independentes.

O desafio é construir do zero uma infraestrutura web completamente containerizada, utilizando Dockerfiles customizados para cada serviço.

A stack é composta por:

- **NGINX** — Reverse proxy com TLSv1.2/1.3, ponto único de entrada na porta ${NGINX_EXTERNAL_PORT}
- **WordPress + PHP-FPM** — Sistema de gerenciamento de conteúdo conectado ao MariaDB
- **MariaDB** — Banco de dados relacional para o WordPress
- **Adminer** _(bônus)_ — Ferramenta leve de administração de banco de dados via HTTPS (`/adminer`)
- **Site Estático** _(bônus)_ — Página HTML simples via HTTPS (`/static`)
- **Redis** _(bônus)_ — Cache em memória para o WordPress na porta 6379 (rede interna)
- **FTP** _(bônus)_ — Acesso ao volume do WordPress via porta ${FTP_EXTERNAL_PORT} e portas passivas 30000-30009
- **Dashboard** _(bônus)_ — Monitor de status dos serviços via HTTPS (`/dashboard`)

Todos os serviços rodam em containers próprios, se comunicam por uma rede bridge dedicada do Docker e persistem dados via bind mounts no host.

---

## Instruções

### Pré-requisitos

- Docker e Docker Compose instalados
- Ambiente Unix-like (Linux / macOS / WSL)
- `make` instalado

### Setup

1. Clone o repositório
2. Execute `make` ou `make up`

### Acessando os Serviços

| Serviço           | URL                                                      |
| ----------------- | -------------------------------------------------------- |
| WordPress (HTTPS) | `https://${USER}.42.fr`                                  |
| Adminer           | `https://${USER}.42.fr/adminer`                          |
| Site Estático     | `https://${USER}.42.fr/static`                           |
| Redis             | Porta ${REDIS_EXTERNAL_PORT} (rede interna apenas)       |
| FTP               | Porta ${FTP_EXTERNAL_PORT} + portas passivas 30000-30009 |
| Dashboard         | `https://${USER}.42.fr/dashboard`                        |

### Parando

```bash
make down   # para os containers
make clean  # para containers, remove volumes e imagens
```

---

## Recursos

- [Documentação Docker](https://docs.docker.com/)
- [Especificação Docker Compose](https://docs.docker.com/compose/compose-file/)
- [Guia para Iniciantes do NGINX](https://nginx.org/en/docs/beginners_guide.html)
- [WordPress Codex](https://codex.wordpress.org/)
- [Base de Conhecimento MariaDB](https://mariadb.com/kb/en/)

### Uso de IA

A IA foi utilizada para auxiliar em:

- Revisão dos Dockerfiles e scripts de inicialização
- Estudo e entendimento de conceitos de Docker como networking, volumes e secrets
- Depuração de problemas durante o desenvolvimento (permissões, rede, gerenciamento de processos)

---

## Descrição do Projeto

### Máquinas Virtuais vs Docker

| Aspecto           | Máquina Virtual                                      | Container Docker                                                        |
| ----------------- | ---------------------------------------------------- | ----------------------------------------------------------------------- |
| **SO**            | Cada VM roda um SO guest completo com kernel próprio | Containers compartilham o kernel do host                                |
| **Overhead**      | Pesado (GBs de disco, minutos para iniciar)          | Leve (MBs de disco, segundos para iniciar)                              |
| **Isolamento**    | Isolamento forte a nível de hardware via hypervisor  | Isolamento a nível de processo via cgroups* e namespaces*               |
| **Portabilidade** | Difícil de mover entre hypervisors                   | Altamente portátil via imagens; roda igual em qualquer lugar com Docker |
| **Caso de uso**   | Rodar SOs completamente diferentes, apps legados     | Microsserviços, CI/CD, stacks web escaláveis                            |

> \*cgroups e namespaces são recursos do kernel Linux que permitem isolar recursos (CPU, memória, rede, etc.) e processos entre containers.

Neste projeto, Docker fornece justamente a capacidade de múltiplos serviços leves (NGINX, WordPress, MariaDB) rodando lado a lado com mínimo overhead e inicialização rápida.

### Secrets vs Variáveis de Ambiente

| Aspecto           | Variáveis de Ambiente                                      | Docker Secrets                                                             |
| ----------------- | ---------------------------------------------------------- | -------------------------------------------------------------------------- |
| **Armazenamento** | Passadas diretamente ao container em tempo de execução     | Armazenadas em mount tmpfs\* criptografado/restrito dentro do container    |
| **Exposição**     | Visíveis em `docker inspect`, listas de processos e logs   | Montadas como arquivos em `/run/secrets/`; não aparecem diretamente no env |
| **Rotação**       | Requer restart do container                                | Podem ser atualizadas independentemente e relidas pela aplicação           |
| **Caso de uso**   | Configuração não-sensível (nome do domínio, nome do banco) | Senhas, chaves de API, tokens                                              |

> \*tmpfs é um sistema de arquivos em memória que não persiste no disco e é usado para armazenar dados sensíveis temporariamente.

Neste projeto, **variáveis de ambiente** (via `.env`) armazenam dados não-sensíveis como `DOMAIN_NAME`, `MYSQL_DATABASE` e `MYSQL_USER`. **Docker Secrets** armazenam credenciais sensíveis (`db_password.txt`, `db_root_password.txt`, `credentials.txt`), que são montados como arquivos read-only dentro dos containers e lidos pelos scripts de inicialização.

### Docker Network vs Host Network

| Aspecto                | Docker Bridge Network                                                                        | Host Network                                                          |
| ---------------------- | -------------------------------------------------------------------------------------------- | --------------------------------------------------------------------- |
| **Isolamento**         | Containers têm IPs internos próprios; portas devem ser explicitamente publicadas             | Container compartilha a stack de rede do host diretamente             |
| **DNS**                | Docker provê resolução automática de DNS entre containers pelo nome do serviço               | Sem DNS automático container-para-container                           |
| **Conflitos de Porta** | Containers podem usar a mesma porta interna; apenas a porta publicada no host deve ser única | Compartilhamento direto de portas com o host; conflitos são imediatos |
| **Segurança**          | Mais seguro; tráfego é NATado e controlável                                                  | Menos isolado; container tem acesso total às interfaces do host       |

> NATado é o processo de traduzir endereços IP de uma rede privada para um endereço IP público.

Este projeto usa uma **rede bridge dedicada (`inception`)** para que os containers se comuniquem de forma segura pelo nome do serviço (`mariadb`, `wordpress`, `nginx`, etc.) sem expor portas desnecessárias no host.

### Docker Volumes vs Bind Mounts

| Aspecto           | Docker Volumes                                                                       | Bind Mounts                                                                        |
| ----------------- | ------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------- |
| **Gerenciamento** | Gerenciados pelo Docker (`docker volume ...`)                                        | Gerenciados pelo filesystem do host                                                |
| **Caminho**       | Vivem dentro da área de armazenamento interna do Docker (`/var/lib/docker/volumes/`) | Vivem em qualquer lugar do disco do host                                           |
| **Performance**   | Otimizados para Docker; suportam drivers de volume                                   | Performance direta do filesystem do host                                           |
| **Caso de uso**   | Armazenamento portável gerenciado inteiramente pelo Docker                           | Quando o caminho do host deve ser explicitamente conhecido (ex: scripts de backup) |

Este projeto usa **bind mounts** declarados como named volumes no `docker-compose.yml` com `driver: local` e `type: none`, apontando para caminhos explícitos no host (`/home/${USER}/data/mariadb` e `/home/${USER}/data/wordpress`). Isso torna a persistência de dados transparente e fácil de localizar para backup ou inspeção.
