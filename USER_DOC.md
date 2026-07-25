# Documentação do Usuário

## Serviços Fornecidos pela Stack

| Serviço | Função | Acesso |
|---|---|---|
| **NGINX** | Reverse proxy HTTPS e servidor de arquivos estáticos | `https://${USER}.42.fr` (porta 443) |
| **WordPress** | Sistema de gerenciamento de conteúdo (PHP-FPM) | Via NGINX em HTTPS |
| **MariaDB** | Banco de dados compatível com MySQL para o WordPress | Apenas internamente (porta 3306) |
| **Adminer** *(bônus)* | Ferramenta web de administração de banco de dados | `http://localhost:8080` |
| **Site Estático** *(bônus)* | Página de showcase em HTML | `http://localhost:8081` |
| **Redis** *(bônus)* | Cache em memória para o WordPress | Apenas internamente (porta 6379) |
| **FTP** *(bônus)* | Servidor FTP para upload de arquivos | `ftp://localhost:21` |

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

### Painel de Administração do WordPress

```
open https://${USER}.42.fr/wp-admin
```

Credenciais de login do WordPress:
- **Usuário:** `${USER}`
- **Senha:** conteúdo de `secrets/credentials.txt`

### Adminer (Ferramenta de Banco de Dados)

```
open http://localhost:8080
```

Credenciais para o Adminer:
- **Sistema:** MySQL
- **Servidor:** `mariadb`
- **Usuário:** `${USER}`
- **Senha:** *(conteúdo de `secrets/db_password.txt`)*
- **Banco de dados:** `wordpress`

### Site Estático
```
open http://localhost:8081
```

### FTP

- **Host:** `localhost`
- **Porta:** `21`
- **Usuário:** `${USER}`
- **Senha:** conteúdo de `secrets/credentials.txt`

### Testar FTP via Terminal

Você pode validar o serviço usando um cliente FTP comum, sem criar scripts.

1. Abra o Terminal.
2. No prompt que aparecer, digite `ftp localhost` e pressione Enter.
3. Quando o programa pedir o login, digite `${USER}` e pressione Enter.
4. Quando pedir a senha, digite o conteúdo de `secrets/credentials.txt` e pressione Enter.
5. Depois da conexão, digite `ls` para ver a pasta remota.
6. Envie qualquer arquivo existente na pasta local a qual executou o comando `ftp` Ex: `put Makefile` (caso tenha executado na raiz).
7. Abra o gerenciador de arquivos `nautilus /home/${USER}/data/wordpress/` para confirmar que o arquivo apareceu.

---

## Localizando e Gerenciando Credenciais

Todas as credenciais sensíveis são armazenadas como arquivos de texto simples dentro do diretório `secrets/` na raiz do projeto. 

> Os arquivos são ignorados pelo Git por segurança.

| Arquivo | Propósito |
|---|---|
| `secrets/db_password.txt` | Senha do usuário do MariaDB (usada pelo WordPress e Adminer) |
| `secrets/db_root_password.txt` | Senha de root do MariaDB |
| `secrets/credentials.txt` | Senha do usuário administrador do WordPress |

---

## Verificando se os Serviços Estão Rodando Corretamente

### Listar containers em execução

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

### Verificar status do Redis Cache

```bash
# Verifica se o WordPress está conectado ao Redis
docker exec wordpress wp redis status --allow-root
```
O resultado deve mostrar `Status: Connected` e `Ping: PONG`.

```bash
# Conta quantas chaves o WordPress gravou no Redis
docker exec redis redis-cli dbsize
```
Deve retornar um número maior que zero se o cache estiver funcionando.

### Testar endpoints com curl

```bash
# WordPress HTTPS
curl -k -I https://${USER}.42.fr

# Adminer
curl -I http://localhost:8080

# Site estático
curl -I http://localhost:8081
```

Todos devem retornar o status HTTP `200` (ou `302` para redirecionamentos do WordPress).

### Verificar dados persistentes no host

```bash
ls -la /home/${USER}/data/mariadb
ls -la /home/${USER}/data/wordpress
```

Esses diretórios devem conter os arquivos do banco de dados e os arquivos do WordPress, respectivamente.
