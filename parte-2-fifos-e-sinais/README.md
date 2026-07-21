# Parte 2 — Cliente-Servidor com FIFOs e Sinais

> 🇬🇧 A client-server session-authentication system in C, using `fork()`, Unix signals (`SIGINT`, `SIGCHLD`, `SIGUSR1/2`, `SIGALRM`) and named pipes (FIFOs) for inter-process communication.

## Objetivo
Simular a gestão de sessões de autenticação de utilizadores no quiosque **Kiosk-IUL**, com um modelo cliente-servidor baseado em processos, sinais e named pipes.

## Arquitetura
- **`servidor.c`** — processo principal que aceita pedidos de login através de um FIFO (`servidor.fifo`) e cria, por cada pedido, um processo filho **Servidor Dedicado** (via `fork()`) responsável por validar as credenciais e gerir a sessão desse cliente.
- **`cliente.c`** — processo que envia um pedido de login ao Servidor e aguarda resposta através do seu próprio FIFO (`cli-<pid>.fifo`).
- Comunicação entre Servidor Dedicado e Cliente feita através de FIFOs dedicados (`sd-<pid>.fifo`).
- Coordenação entre processos via sinais Unix:
  - `SIGINT` — encerramento controlado do Servidor (Ctrl+C) ou cancelamento pelo Cliente
  - `SIGCHLD` — o Servidor é notificado quando um Servidor Dedicado termina
  - `SIGUSR1` / `SIGUSR2` — notificação de shutdown entre Servidor → Servidor Dedicado → Cliente
  - `SIGALRM` — timeout do lado do Cliente se o Servidor não responder a tempo

## Ficheiros
- `servidor.c`, `cliente.c` — implementação dos dois módulos
- `common.h` — estruturas de dados partilhadas (`Login`) e constantes
- `so_utils.h` — macros de logging fornecidas pela faculdade (`so_success`, `so_error`, `so_debug`)

## Compilar e correr
```bash
gcc servidor.c -o servidor
gcc cliente.c -o cliente

./servidor        # num terminal
./cliente         # noutro terminal
```

> ⚠️ **Nota de ambiente:** `so_utils.h` inclui um ficheiro específico do laboratório do ISCTE (`/home/so/reference/so_define-colours.h`), que define códigos de cor para o output. Para compilar fora desse ambiente, cria um ficheiro vazio (ou com as tuas próprias definições de cor) nesse caminho, ou remove esse `#include` de `so_utils.h`.

É também necessário um ficheiro `bd_utilizadores.dat` (formato binário, estrutura `Login`) na diretoria de execução — ver o enunciado (`so-2022-practical-assignment-part-2-v5.pdf`, incluído nesta pasta) para o formato e ferramentas de geração desse ficheiro.
