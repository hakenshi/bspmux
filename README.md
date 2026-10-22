# bspmux

> Um multiplexador de terminal enxuto, orientado a teclado, com motor de árvore binária (BSPWM), auto-tiling e persistência de sessão contínua. Sem leader keys, sem inchaço de plugins e sem arquivos de configuração gigantescos.

---

## 1. O Problema & O Manifesto

O `tmux` acumulou três décadas de complexidade. Ele reimplementou um editor de texto (copy mode), uma linguagem de script inteira com parsers de formatação em string, e impõe o uso de atalhos bizarros com *leader key* (`Ctrl-b`) que quebram o fluxo de trabalho moderno.

O **bspmux** é a resposta minimalista inspirada no **bspwm**:
1. **Zero Leader Key:** Comandos executados diretamente via modificadores (`Alt`) ou cliques do mouse.
2. **Auto-Tiling:** A tela é fatiada automaticamente usando uma árvore de partição binária (BSP). Você aperta uma tecla e o espaço é dividido pelo lado mais proporcional.
3. **Persistência Nativa Automática:** Spawne uma janela, redimensione ou feche — o estado é gravado atomicamente no disco instantaneamente. Reinicie e tudo volta de onde parou.
4. **Neovim como Cidadão de Primeira Classe:** Latência mínima, repasse transparente de sequências de escape, área de transferência unificada via OSC 52 e suporte a modos modernos de teclado e mouse.
5. **UI Espartana:** Linhas divisórias finas de 1 caractere, destaque visual sutil em verde no pane ativo e uma barra de rodapé de exatamente 1 linha.

---

## 2. Interface do Usuário (UI)

Inspirada na simplicidade máxima:

```
┌──────────────────────────────────┬──────────────────────────────────┐
│ $ fish                           │ ~/projects/bspmux                │
│ Type help for instructions       │ $ nvim main.go                   │
│                                  │                                  │
│                                  │                                  │
│                                  │                                  │
│                                  │                                  │
│                                  │                                  │
│                                  │                                  │
└──────────────────────────────────┴──────────────────────────────────┘
 0  1:fish*  2:nvim                                  Oct 22 05:33 makima
```

* **Divisores:** Apenas 1 caractere de largura (`│` ou `─`). O separador adjacente ao pane focado fica verde; os demais permanecem na cor discreta do terminal.
* **Rodapé (1 Linha):**
  * **Esquerda:** Índice da sessão e lista de workspaces (`0  1:fish*  2:nvim`).
  * **Direita:** Data, hora e hostname do sistema.
* **Fontes:** Funciona em qualquer terminal sem necessidade de fontes patchadas (Nerd Fonts).

---

## 3. Mapa de Controles (In-Band / Zero Prefix)

Todas as ações acontecem diretamente dentro da TUI, sem necessidade de pressionar prefixos:

| Tecla / Ação | Função |
| :--- | :--- |
| `Alt + Enter` | **Auto-Split:** Divide o pane focado pelo lado mais longo (vertical se $w > 2h$, senão horizontal) |
| `Alt + q` | **Fechar:** Encerra o pane atual e reequilibra a árvore |
| `Alt + h/j/k/l` | **Navegação:** Move o foco direcionalmente entre os panes adjacentes |
| `Alt + 1..9` | **Workspaces:** Alterna imediatamente para a workspace selecionada |
| `Alt + Shift + 1..9`| **Mover:** Move o pane focado para a workspace informada |
| **Clique do Mouse** | Foca no pane clicado |
| **Arrasto na Borda** | Redimensiona a proporção da divisão em tempo real |

---

## 4. Persistência & Auto-Save Reativo

Esqueça plugins externos como `tmux-resurrect`. A persistência é nativa:

* **Orientada a Eventos:** Qualquer mutação na árvore (criar pane, fechar pane, trocar workspace) dispara imediatamente a gravação do estado em `~/.local/share/bspmux/sessions/`.
* **Debounce em Resize:** Eventos contínuos de redimensionamento usam uma janela de 100ms a 200ms para evitar I/O desnecessário no disco.
* **Gravação Atômica:** O estado é escrito em um arquivo temporário e atômico via `rename()` no filesystem do Linux, prevenindo qualquer corrupção por queda de energia.
* **Inspeção de Processos (`/proc`):**
  * Diretório de trabalho atual recuperado inspecionando `/proc/<PID>/cwd`.
  * Comando em execução recuperado via `/proc/<PID>/cmdline`.
* **Auto-Retomada:** Ao executar o binário, ele lê a sessão anterior e restaura a geometria, pastas e comandos.

---

## 5. Estrutura Recomendada do Projeto

```
bspmux/
├── cmd/
│   └── bspmux/
│       └── main.go         # Ponto de entrada: inicializa terminal cru e loop de eventos
├── internal/
│   ├── bsp/                # Motor de árvore binária pura (nós, splits e cálculo de retângulos)
│   ├── pty/                # Gerenciamento de processos filhos via PTY (pseudo-terminais)
│   ├── vt/                 # Matriz de células e parser VT/ANSI em memória
│   ├── ui/                 # Compositor: desenha divisores finos e barra de rodapé
│   └── session/            # Serialização atômica JSON e leitura do /proc
├── go.mod
└── README.md
```

---

## 6. Por que Go é Perfeito para Aprender Aqui (vs C)

1. **Manipulação de Texto e Strings Real:**
   * Em C, trabalhar com strings exige `malloc`, `free`, cuidar de `\0` nulo e correr risco de *buffer overflow*.
   * Em Go, `string` e slices de bytes (`[]byte`) são primitivas nativas de primeira classe, seguras e eficientes.
2. **Goroutines para Concorrência em PTYs:**
   * Cada pane tem um processo cuspindo dados em tempo real. Em Go, você simplesmente inicia uma goroutine (`go func() { ... }()`) para ler de cada PTY de forma assíncrona, sem precisar lidar com `epoll` ou `libevent` manual em C.
3. **Ponteiros Explícitos sem Aritmética Suja:**
   * O modelo de árvore BSP é excelente para dominar **structs e ponteiros** (`*Node`), sem o perigo de corromper a memória como em C.
4. **Chamadas de Sistema Diretas no Linux:**
   * Go compila para um binário estático único sem dependências externas e tem acesso direto às chamadas de sistema (`syscall`, `ioctl`, `signals`).

---

## 7. Roteiro de Desenvolvimento (Passo a Passo)

### Marco 1: A Árvore BSP Pura (Sem Terminal)
* Crie o pacote `internal/bsp`.
* Defina as structs `Node` com ponteiros `Left` e `Right`, tipo de divisão (`Vertical` ou `Horizontal`) e proporção (`Ratio`).
* Implemente a função de cálculo de geometria: dada uma largura $W$ e altura $H$, calcule recursivamente as coordenadas `(x, y, w, h)` de cada folha.

### Marco 2: O Primeiro PTY em Raw Mode
* Use `golang.org/x/term` para colocar o terminal host em *Raw Mode*.
* Use `github.com/creack/pty` para spawnar o `/bin/bash` ou `/bin/fish`.
* Conecte o `os.Stdin` no PTY e a saída do PTY no `os.Stdout`.

### Marco 3: Dois Panes e o Compositor Inicial
* Aloque uma matriz 2D de células (`Cell{Rune, Color}`) para cada pane.
* Faça o compositor juntar os dois buffers na tela desenhando a linha vertical (`│`) no meio.
* Intercepte `Alt+Enter` no stdin para disparar o split e enviar sinais de redimensionamento (`SIGWINCH` / `TIOCSWINSZ`) para os PTYs.

### Marco 4: Navegação, Workspaces e Foco
* Adicione o vetor de workspaces `[]*Workspace`.
* Implemente os atalhos `Alt+h/j/k/l` e `Alt+1..9`.
* Mude a cor do divisor adjacente ao pane focado para verde.

### Marco 5: Auto-Save e Inspeção do `/proc`
* Implemente a persistência JSON acionada por eventos.
* Leia `/proc/<PID>/cwd` para salvar o caminho exato onde o usuário estava.
* Ao iniciar o programa, recrie a árvore a partir do arquivo salvo.
