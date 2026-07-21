# Parte 3 — IPC e Concorrência (System V)

> 🇬🇧 An evolution of Part 2 using System V IPC: shared memory for the shared user/product lists, semaphores for mutual exclusion under concurrent access, and message queues for client-server communication.

## Objetivo
Reimplementar a gestão de sessões e compras do quiosque **Kiosk-IUL** usando mecanismos de **IPC System V**, em vez de FIFOs — introduzindo memória partilhada entre processos e sincronização explícita via semáforos.

## Arquitetura
- **`servidor.c`** — na arranque, cria/liga:
  - uma **memória partilhada** (`shmget`/`shmat`) com as listas de utilizadores e produtos, carregadas a partir dos ficheiros `bd_utilizadores.dat` e `bd_produtos.dat`;
  - uma **fila de mensagens** (`msgget`) para receber pedidos de login e comunicar com os clientes;
  - um grupo de **três semáforos** (`semget`): um para exclusão mútua na lista de utilizadores, outro para a lista de produtos, e outro para controlo do número de Servidores Dedicados.
  
  Por cada pedido de login recebido, cria um processo filho **Servidor Dedicado** (`fork()`) que autentica o utilizador, envia a lista de produtos disponíveis e processa a compra.
- **`cliente.c`** — envia o pedido de login para a fila de mensagens, recebe a lista de produtos, escolhe um produto e recebe a confirmação da compra.
- Sinais Unix continuam a ser usados para coordenação de shutdown (`SIGINT`, `SIGCHLD`, `SIGUSR1`, `SIGUSR2`, `SIGALRM`), à semelhança da Parte 2.

## Mecanismos de concorrência
- **Memória partilhada** (`shmget`, `shmat`, `shmdt`) — listas de utilizadores e produtos acessíveis por todos os processos Servidor Dedicado
- **Semáforos** (`semget`, `semctl`, `semop`) — exclusão mútua sem *busy-waiting* no acesso às listas partilhadas (ex: decremento de stock em concorrência)
- **Filas de mensagens** (`msgget`, `msgsnd`, `msgrcv`) — substituem os FIFOs da Parte 2, usando o PID de cada processo como `msgType` para encaminhar mensagens ao destinatário certo

## Ficheiros
- `servidor.c`, `cliente.c` — implementação dos dois módulos
- `common.h` — estruturas de dados partilhadas (`Login`, `Produto`, `MsgContent`), chave IPC e constantes
- `so_utils.h` — macros de logging fornecidas pela faculdade

## Compilar e correr
```bash
gcc servidor.c -o servidor
gcc cliente.c -o cliente

./servidor        # num terminal
./cliente         # noutro(s) terminal(is) — suporta múltiplos clientes em simultâneo
```

> ⚠️ **Nota de ambiente:** tal como na Parte 2, `so_utils.h` depende de um header específico do laboratório do ISCTE (`/home/so/reference/so_define-colours.h`), não incluído neste repositório. Substitui esse `#include` por uma versão própria para compilar fora desse ambiente.

São também necessários os ficheiros `bd_utilizadores.dat` e `bd_produtos.dat` (formato binário) na diretoria de execução — ver o enunciado (`so-2022-practical-assignment-part-3-v2.pdf`, incluído nesta pasta) para o formato e ferramentas de geração desses ficheiros.

## Limpeza de recursos IPC
Se o Servidor terminar de forma anormal (ex: `kill -9`), os recursos IPC (memória partilhada, semáforos, fila de mensagens) podem ficar "presos" no sistema. Para os listar e remover manualmente:
```bash
ipcs            # lista os recursos IPC ativos
ipcrm -m <id>   # remove memória partilhada
ipcrm -s <id>   # remove semáforo
ipcrm -q <id>   # remove fila de mensagens
```
