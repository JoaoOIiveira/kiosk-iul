# Kiosk-IUL — Sistema de Gestão de Máquina de Vendas Automática

> 🇬🇧 **English summary:** Kiosk-IUL is a vending-machine management system built for the Operating Systems course at ISCTE-IUL. It was developed in three progressive stages: (1) shell scripting with flat-file persistence, (2) a client-server architecture using named pipes (FIFOs) and Unix signals, and (3) a fully concurrent client-server system using System V IPC — shared memory, semaphores, and message queues. Each stage lives in its own folder with a dedicated README, source code, and the original assignment spec. See below for details (in Portuguese).

## Sobre o projeto

Projeto académico da cadeira de **Sistemas Operativos** (ISCTE-IUL, ano letivo 2022/2023), desenvolvido individualmente ao longo de um semestre em três fases progressivas. O objetivo é simular a gestão de um quiosque automático de mercearias — aberto 24h e sem intervenção humana — que permite a utilizadores registados consultar saldo, comprar produtos e repor stock.

Cada fase reutiliza o conceito de negócio da anterior, mas troca a tecnologia de sistemas subjacente, o que torna este projeto um bom exemplo de como o **mesmo problema pode ser resolvido a níveis de abstração e complexidade diferentes**.

## Arquitetura em 3 fases

| Fase | Tecnologia | Foco |
|---|---|---|
| [Parte 1](./parte-1-shell-scripting) | Shell scripting (bash) | Lógica de negócio, persistência em ficheiros de texto |
| [Parte 2](./parte-2-fifos-e-sinais) | C — FIFOs e Sinais | Processos, `fork`, sinais Unix, named pipes |
| [Parte 3](./parte-3-ipc-e-concorrencia) | C — IPC System V | Memória partilhada, semáforos, filas de mensagens |

### Parte 1 — Shell Scripting
Conjunto de scripts bash que implementam toda a lógica de negócio (registo de utilizadores, compra de produtos, reposição semanal de stock via `cron`, estatísticas de vendas) usando ficheiros de texto simples como base de dados, agregados num menu interativo.

### Parte 2 — Cliente-Servidor com FIFOs e Sinais
Reescrita em C com arquitetura cliente-servidor: um processo **Servidor** cria um processo filho ("**Servidor Dedicado**") por cada sessão de autenticação usando `fork()`. A comunicação entre Cliente e Servidor é feita através de **named pipes (FIFOs)**, e a coordenação entre processos usa **sinais Unix** (`SIGINT`, `SIGCHLD`, `SIGUSR1`, `SIGUSR2`, `SIGALRM`).

### Parte 3 — IPC e Concorrência (System V)
Evolução da Parte 2: os FIFOs dão lugar a mecanismos de **IPC System V** — as listas de utilizadores e produtos passam a residir em **memória partilhada** (`shmget`/`shmat`), o acesso concorrente a essas listas é protegido por **semáforos** (`semget`/`semop`), e a comunicação Cliente-Servidor passa a ser feita por **filas de mensagens** (`msgget`/`msgsnd`/`msgrcv`).

## Conceitos técnicos demonstrados
- Shell scripting (bash) — parsing de argumentos, validação de input, manipulação de ficheiros de texto
- Automação com `cron`
- Criação e gestão de processos (`fork`, `wait`)
- Tratamento de sinais Unix (`SIGINT`, `SIGCHLD`, `SIGUSR1`, `SIGUSR2`, `SIGALRM`)
- Comunicação entre processos (IPC): named pipes, memória partilhada, filas de mensagens
- Sincronização e exclusão mútua com semáforos
- Programação concorrente e distribuída em C

## Estrutura do repositório
```
kiosk-iul/
├── parte-1-shell-scripting/      # Scripts bash + automação cron
├── parte-2-fifos-e-sinais/       # Cliente-servidor em C: FIFOs + sinais
└── parte-3-ipc-e-concorrencia/   # Cliente-servidor em C: SHM + semáforos + filas de mensagens
```

## Nota sobre o ambiente de execução
Este projeto foi desenvolvido e avaliado no ambiente Linux do laboratório do ISCTE-IUL ("Tigre"), que disponibiliza um header auxiliar (`so_utils.h`) com macros de logging (`so_success`, `so_error`, `so_debug`). Esse header depende, por sua vez, de um ficheiro específico do laboratório (`/home/so/reference/so_define-colours.h`) que não está incluído neste repositório. Para compilar e correr localmente fora desse ambiente, é necessário substituir esse include por uma versão própria (ou stub) — ver detalhes no README de cada parte em C.
