# Documentação do Usuário

## Serviços Fornecidos

| Serviço                     | Função                                               | Acesso                                   |
|-----------------------------|------------------------------------------------------|------------------------------------------|
| **NGINX**                   | Reverse proxy HTTPS e servidor de arquivos estáticos | `https://${USER}.42.fr`                  |
| **WordPress**               | Sistema de gerenciamento de conteúdo (PHP-FPM)       | Via NGINX em HTTPS                       |
| **MariaDB**                 | Banco de dados compatível com MySQL para o WordPress | Apenas internamente                      |
| **Adminer** *(bônus)*       | Ferramenta web de administração de banco de dados    | `https://${USER}.42.fr/adminer`          |
| **Site Estático** *(bônus)* | Página de showcase em HTML                           | `https://${USER}.42.fr/static`           |
| **Redis** *(bônus)*         | Cache em memória para o WordPress                    | Apenas internamente                      |
| **FTP** *(bônus)*           | Servidor FTP para upload de arquivos                 | `ftp://localhost:21`                     |
| **Dashboard** *(bônus)*     | Monitor de status dos serviços                       | `https://${USER}.42.fr/dashboard`        |

---

## Iniciando e Parando o Projeto

### Iniciar tudo
```bash
make up
```
Isso compila as imagens (se necessário), cria os diretórios de dados e inicia todos os containers em background.

### Parar os containers
```bash
make down
```
Para todos os containers sem deletar os dados persistentes.

### Reset completo (containers + volumes + imagens)
```bash
make clean
```
**Obs:** isso remove os diretórios de bind mount no host (`/home/${USER}/data/mariadb` e `/home/${USER}/data/wordpress`).

### Reiniciar
```bash
make re
```
Executa `make clean` seguido de `make up`.

## Acessando o Site e o Painel de Administração

### WordPress (HTTPS)

Abra o navegador e acesse:

```
open https://${USER}.42.fr
```
Como o certificado é autoassinado, o navegador vai mostrar um aviso. Clique em **Avançado** → **Prosseguir** (ou equivalente) para continuar.

### Certificado SSL Autoassinado

Para validar o certificado SSL autoassinado, você pode usar o comando `openssl`:

```bash
openssl s_client -connect ${USER}.42.fr:443 -servername ${USER}.42.fr | grep TLS
```

Ou via `curl`:

```bash
curl -vk https://${USER}.42.fr | grep TLS
```

Ou via navegador, clicando no cadeado na barra de endereço e visualizando os detalhes do certificado.

### Painel de Administração do WordPress

```
open https://${USER}.42.fr/wp-admin
```

Credenciais de login do WordPress:
- **Usuário:** `${USER}`
- **Senha:** conteúdo de `secrets/credentials.txt`

### Banco de Dados MariaDB

Validar se os dados estão sendo persistidos no MariaDB:

```bash
docker exec -it wordpress wp db cli --allow-root
```

> com wp db cli, inicia o shell diretamente com as credenciais do banco de dados configuradas.
> Acessando diretamente: `docker exec -it mariadb mysql -u root -p` (precisa digitar a senha)

Para listar bancos de dados, tabelas e verificar conteúdo:

```sql
SHOW DATABASES;
USE wordpress;
SHOW TABLES;
SELECT * FROM <table>;
```

### Adminer (Ferramenta de Banco de Dados)

```
open https://${USER}.42.fr/adminer
```

Credenciais para o Adminer:
- **Sistema:** MySQL
- **Servidor:** `mariadb`
- **Usuário:** `${USER}`
- **Senha:** *(conteúdo de `secrets/db_password.txt`)*
- **Banco de dados:** `wordpress`

### Site Estático
```
open https://${USER}.42.fr/static
```

### FTP

- **Host:** `localhost`
- **Porta:** `21`
- **Usuário:** `${USER}`
- **Senha:** conteúdo de `secrets/credentials.txt`

### Validar FTP via Terminal

Para validar o serviço usando um cliente FTP comum:

1. Abra o Terminal.
2. Digite `ftp localhost` e pressione Enter.
3. Digite `${USER}` e pressione Enter.
4. Digite o conteúdo de `secrets/credentials.txt`.
5. Depois da conexão, digite `ls` para ver a pasta remota.
6. Envie qualquer arquivo existente na pasta local a qual executou o comando `ftp` Ex: `put Makefile` (caso tenha executado na raiz).
7. Abra o gerenciador de arquivos `nautilus /home/${USER}/data/wordpress/` para confirmar que o arquivo apareceu.

---

### Validar Cache Redis

```bash
# Verifica se o WordPress está conectado ao Redis
docker exec wordpress wp redis status --allow-root
```
O resultado deve mostrar `Status: Connected`.

```bash
# Conta quantas chaves o WordPress gravou no Redis
docker exec redis redis-cli dbsize
```
Deve retornar um número maior que zero se o cache estiver funcionando.

Também é possível acessar o shell do Redis diretamente:
```bash
docker exec -it redis redis-cli
```

Comandos dentro do shell do Redis:

- `ping` - Verifica se o Redis está respondendo
- `dbsize` - Conta quantas chaves existem no banco
- `keys *` - Lista todas as chaves
- `info` - Mostra informações detalhadas do Redis

### Dashboard de Monitoramento

```
open https://${USER}.42.fr/dashboard
```

Caso um serviço esteja inativo, o dashboard mostrará o status como **DOWN**.

Para validar o comportamento, pare algum container, por exemplo:

```bash
docker stop static
```

A pagina do dashboard deve atualizar e mostrar o status do serviço como **DOWN**.

> Para reiniciar o serviço, execute:

```bash
docker start static
```

## Verificando se os Serviços Estão Rodando Corretamente

### Listar containers em execução

Com docker compose:

> Deve estar dentro da pasta `srcs` para executar o comando abaixo.

```bash
docker-compose ps
```

Ou diretamente via docker:

```bash
docker ps
```
Você deve ver `nginx`, `wordpress`, `mariadb`, `adminer`, `static`, `redis` e `ftp` todos com status **Up**.

### Verificar logs dos containers

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
docker logs adminer
docker logs static
docker logs redis
docker logs ftp
```

### Testar endpoints com curl

```bash
# WordPress HTTPS
curl -k -I https://${USER}.42.fr

# Adminer HTTPS
curl -k -I https://${USER}.42.fr/adminer/

# Site estático HTTPS
curl -k -I https://${USER}.42.fr/static/

# Dashboard HTTPS
curl -k -I https://${USER}.42.fr/dashboard/
```

### Verificar dados persistentes no host

```bash
ls -la /home/${USER}/data/mariadb
ls -la /home/${USER}/data/wordpress
```

Esses diretórios devem conter os arquivos do banco de dados e os arquivos do WordPress, respectivamente.
