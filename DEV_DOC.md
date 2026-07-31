# Documentação do Desenvolvedor

## Configurando o Ambiente do Zero

### 1. Pré-requisitos

- Docker Engine (>= 20.10) e Docker Compose (>= 2.0)
- `make`
- Uma conta de usuário com privilégios no Docker (ou adicione seu usuário ao grupo `docker`)

### 2. Clonar o Repositório

```bash
git clone <url-do-repositorio> inception
cd inception
```

### 3. Configurar o Domínio

Um script de setup é chamado automaticamente pelo `make up` para adicionar o domínio em `/etc/hosts`:

```
127.0.0.1  ${USER}.42.fr
```

Se preferir fazer manualmente:

```bash
sudo sh -c 'echo "127.0.0.1 ${USER}.42.fr" >> /etc/hosts'
```

### 4. Criar os Arquivos de Secret

Na primeira execução, o make irá solicitar as senhas para criar os arquivos de secret.

Se preferir fazer manualmente, crie o diretório `secrets/` e os arquivos necessários:

```bash
mkdir -p secrets
echo "senha_usuario_mariadb" > secrets/db_password.txt
echo "senha_root_mariadb" > secrets/db_root_password.txt
echo "senha_admin_wp" > secrets/credentials.txt
```

### 5. Revisar Variáveis de Ambiente

O arquivo `srcs/.env` contém configurações não-sensíveis.

### 6. Criar Diretórios de Dados

O `make up` faz isso automaticamente, mas também pode ser feito manualmente:

```bash
mkdir -p /home/$USER/data/mariadb
mkdir -p /home/$USER/data/wordpress
```

---

## Compilando e Iniciando o Projeto

### Compilar e iniciar todos os serviços

```bash
make up
```

Isso executa os seguintes passos:

1. Roda `./srcs/requirements/tools/setup.sh` (adiciona o domínio em `/etc/hosts`)
2. Cria os arquivos com senhas em `secrets/` se não existirem
3. Cria `/home/$USER/data/mariadb` e `/home/$USER/data/wordpress`
4. Compila as imagens Docker a partir dos Dockerfiles em `srcs/requirements/`
5. Inicia os containers via `docker compose -f ./srcs/docker-compose.yml up --build -d`

### Verificar o build

```bash
docker ps
```
Resultado esperado: todos os 8 containers (`nginx`, `wordpress`, `mariadb`, `adminer`, `static`, `redis`, `ftp`, `dashboard`) com status **Up**.

---

## Comandos Relevantes para Gerenciar Containers e Volumes

### Containers

```bash
# Ver todos os containers em execução
docker ps

# Ver todos os containers (incluindo parados)
docker ps -a

# Parar um container específico
docker stop <nome_do_container>

# Reiniciar um container específico
docker restart <nome_do_container>

# Remover um container parado
docker rm <nome_do_container>

# Executar um shell dentro de um container em execução
docker exec -it <nome_do_container> bash
```

### Logs

```bash
# Ver logs em tempo real
docker logs -f <nome_do_container>

# Ver últimas 50 linhas
docker logs --tail 50 <nome_do_container>
```

### Volumes / Dados

```bash
# Inspecionar um volume nomeado
docker volume inspect srcs_wordpress_data

# Listar todos os volumes
docker volume ls

# Remover volumes não utilizados
docker volume prune
```

### Imagens

```bash
# Listar imagens
docker images

# Remover todas as imagens não utilizadas
docker image prune -a
```

### Atalhos com Docker Compose

```bash
# Recompilar um serviço específico
docker compose -f ./srcs/docker-compose.yml up --build -d <nome_do_servico>

# Ver logs do compose
docker compose -f ./srcs/docker-compose.yml logs -f

# Validar o arquivo compose
docker compose -f ./srcs/docker-compose.yml config
```

---

## Identificando Onde os Dados São Armazenados e Como Persistem

### Caminhos no Host

| Container | Caminho no Host | Caminho no Container | Conteúdo |
|---|---|---|---|
| **mariadb** | `/home/$USER/data/mariadb` | `/var/lib/mysql` | Arquivos do banco de dados (tabelas do sistema, tabelas do WordPress, usuários) |
| **wordpress** | `/home/$USER/data/wordpress` | `/var/www/html` | Código-fonte do WordPress, temas, plugins, uploads |

Esses são **bind mounts** configurados no `docker-compose.yml` com `driver: local` e `type: none`. Eles não são volumes abstratos do Docker vivendo dentro de `/var/lib/docker/volumes/`; são diretórios reais no filesystem do host.

### Garantias de Persistência

- Parar containers (`make down`) **NÃO deleta** os dados.
- Remover containers (`docker rm`) **NÃO deleta** os dados.
- Somente o `make clean` (que executa `sudo rm -rf /home/$USER/data/...`) deleta os dados.
- Ao deletar os diretórios do host manualmente, o próximo `make up` vai recriá-los vazios, e o MariaDB vai inicializar um banco de dados limpo.

### Inspecionar Dados Manualmente

```bash
# Arquivos do MariaDB
ls /home/$USER/data/mariadb

# Arquivos do WordPress
ls /home/$USER/data/wordpress
```

---

## Referência do Makefile

| Target                | Descrição                                                                                |
|-----------------------|------------------------------------------------------------------------------------------|
| `make` ou `make up`   | Configura hosts, cria diretórios, compila imagens, inicia todos os containers            |
| `make down`           | Para e remove os containers (os dados persistem)                                         |
| `make clean`          | Para containers, remove volumes, remove imagens e deleta os diretórios de dados no host  |
| `make re`             | Executa `make clean` seguido de `make up`                                                |
| `make setup`          | Adiciona o domínio em `/etc/hosts`                                                       |
