# Parte 1 — Shell Scripting (bash)

> 🇬🇧 A set of bash scripts implementing user registration, purchases, weekly stock refill (via `cron`), and sales statistics — using plain text files as the data store.

## Objetivo
Implementar toda a lógica de negócio do quiosque **Kiosk-IUL** através de scripts bash, usando ficheiros de texto como base de dados (sem base de dados real, sem processos concorrentes).

## Scripts

| Script | Função |
|---|---|
| `regista_utilizador.sh` | Regista um novo utilizador ou adiciona saldo a um utilizador existente |
| `compra.sh` | Menu interativo de compra de produtos, com validação de saldo e atualização de stock |
| `refill.sh` | Repõe o stock dos produtos a partir de um ficheiro de reposição, respeitando o stock máximo |
| `stats.sh` | Gera estatísticas: utilizadores mais ativos, produtos mais vendidos, histograma de vendas por categoria |
| `menu.sh` | Menu principal que agrega e invoca todos os scripts anteriores |
| `cron.def` | Configuração do `cron` para agendar `refill.sh` automaticamente às quintas-feiras às 9h17 |

## Como correr
```bash
chmod +x *.sh
./menu.sh
```

O `menu.sh` apresenta um menu interativo que dá acesso a todas as operações (registo, compra, reposição, estatísticas). Os restantes scripts também podem ser corridos individualmente (ver os comentários no início de cada ficheiro para os argumentos esperados).

## Dados de exemplo
Os scripts geram e consomem ficheiros de texto (`utilizadores.txt`, `produtos.txt`, `relatorio_compras.txt`, etc.) na diretoria onde são executados. Não são necessários ficheiros de input adicionais para além dos que os próprios scripts criam.
