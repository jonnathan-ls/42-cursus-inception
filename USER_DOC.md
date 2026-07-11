# Documentação do Usuário

## Serviços Fornecidos pela Stack

| Serviço | Função | Acesso |
|---|---|---|
| **NGINX** | Reverse proxy HTTPS e servidor de arquivos estáticos | `https://${USER}.42.fr` (porta 443) |
| **WordPress** | Sistema de gerenciamento de conteúdo (PHP-FPM) | Via NGINX em HTTPS |
| **MariaDB** | Banco de dados compatível com MySQL para o WordPress | Apenas internamente (porta 3306) |
| **Adminer** | Ferramenta web de administração de banco de dados | `http://localhost:8080` |
| **Site Estático** | Página de showcase em HTML | `http://localhost:8081` |
| **Redis** *(bônus)* | Cache em memória para o WordPress | Apenas internamente (porta 6379) |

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
**Atenção:** isso remove os diretórios de bind mount no host (`/home/${USER}/data/mariadb` e `/home/${USER}/data/wordpress`). Só use se quiser um início completamente limpo.

### Reiniciar
```bash
make re
```
Executa `make clean` seguido de `make up`.

---

## Acessando o Site e o Painel de Administração

### WordPress (HTTPS)
Abra o navegador e acesse:
```
https://${USER}.42.fr
```
Como o certificado é autoassinado, o navegador vai mostrar um aviso. Clique em **Avançado** → **Prosseguir** (ou equivalente) para continuar.

### Painel de Administração do WordPress
```
https://${USER}.42.fr/wp-admin
```

### Adminer (Ferramenta de Banco de Dados)
```
http://localhost:8080
```

Credenciais para o Adminer:
- **Sistema:** MySQL
- **Servidor:** `mariadb`
- **Usuário:** `${USER}`
- **Senha:** *(conteúdo de `secrets/db_password.txt`)*
- **Banco de dados:** `wordpress`

### Site Estático
```
http://localhost:8081
```

---

## Localizando e Gerenciando Credenciais

Todas as credenciais sensíveis são armazenadas como arquivos de texto simples dentro do diretório `secrets/` na raiz do projeto. Esses arquivos são ignorados pelo Git por segurança.

| Arquivo | Propósito |
|---|---|
| `secrets/db_password.txt` | Senha do usuário do MariaDB (usada pelo WordPress e Adminer) |
| `secrets/db_root_password.txt` | Senha de root do MariaDB |
| `secrets/credentials.txt` | Senha do usuário administrador do WordPress |

**Nota:** Nunca commite esses arquivos no Git. O `.gitignore` na raiz do projeto já exclui o diretório `secrets/`.

---

## Verificando se os Serviços Estão Rodando Corretamente

### Listar containers em execução
```bash
docker ps
```
Você deve ver `nginx`, `wordpress`, `mariadb`, `adminer` e `static` todos com status **Up**.

### Verificar logs dos containers
```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
docker logs adminer
docker logs static
docker logs redis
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
Se retornar um número maior que zero, o cache está funcionando.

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
