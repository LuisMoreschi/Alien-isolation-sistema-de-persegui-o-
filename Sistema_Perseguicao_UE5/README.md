# Sistema de Perseguição com Dois Cérebros (Unreal Engine 5)

Sistema de IA para uma criatura que caça o jogador. Ele divide o trabalho em duas camadas:

- **Diretor de Tensão (cérebro macro):** não controla a criatura passo a passo. Ele mede quanta pressão o jogador está sofrendo e decide *quando* apertar e *quando* aliviar.
- **Criatura (cérebro micro):** uma Behavior Tree que só sabe o que os próprios sentidos contam (visão, audição, dano, toque). Ela decide *o que fazer*: investigar, procurar, perseguir, atacar, recuar.

O segredo é a **assimetria de informação**: o diretor sabe onde o jogador está, mas só passa para a criatura uma *região aproximada*. A criatura ainda precisa encontrar o jogador sozinha. Isso cria a sensação de um caçador inteligente, mas que não trapaceia.

---

## 1. Visão geral

```mermaid
flowchart TB
    subgraph ENT["Entradas"]
        J[Jogador e mundo]
        P[Perfil de dificuldade]
    end
    subgraph MACRO["Cérebro macro"]
        D["<b>Diretor de Tensão</b><br/>medidor de ameaça, modo,<br/>tempo de alívio, dica"]
    end
    subgraph MICRO["Cérebro micro"]
        S[Sentidos: visão, som, dano, toque]
        N[Navegação, dutos, nós de bastidor]
        C["<b>Behavior Tree da Criatura</b>"]
    end
    A["<b>Ações no jogo</b><br/>Investigar / Procurar / Perseguir / Atacar / Recuar<br/>(o resultado volta para o jogador e o mundo)"]
    J --> D
    P --> D
    D -->|"modo, região aproximada,<br/>ordem de recuo"| C
    S --> C
    N --> C
    C --> A
```

## 2. Palco e bastidor

A criatura vive em dois "lugares":

- **Palco:** a área jogável, onde o jogador pode vê-la.
- **Bastidor:** a rede de dutos e passagens escondidas. Ela se move por ali sem ser vista, mas ainda ocupa um lugar real no mapa e precisa de tempo para ir de um ponto a outro. Não existe teletransporte arbitrário.

```mermaid
flowchart LR
    B[Bastidor: rede de dutos] -->|sai por um duto| F[Palco]
    F --> S[Busca local pelos sentidos]
    S --> A[Perseguição / ataque]
    A --> R[Recuo]
    R -->|entra no duto mais próximo| B
    B -->|varredura perto da dica do diretor| B
```

## 3. Diretor de Tensão (macro)

### Variáveis

| Variável | Tipo | Função |
|---|---|---|
| `Ameaca` | float 0–1 | Medidor de quanto o jogador está sendo pressionado agora |
| `Modo` | Enum `Caca` / `Alivio` | Fase atual do ciclo |
| `TempoAlivioRestante` | float (s) | Quanto tempo falta para voltar à caça |
| `EncontrosNoTrecho` | int | Encontros intensos já ocorridos no trecho atual |
| `RaioDica` | float (cm) | Imprecisão da região que o diretor passa à criatura |

### Regras (avaliadas a cada 0,1 s)

1. **Ameaça sobe** quando a criatura está no palco e perto do jogador. Sobe mais rápido se ela estiver vendo o jogador.
   `Ameaca += dt / TempoParaEncher × fatorProximidade`
2. **Ameaça desce** devagar quando a criatura está longe ou no bastidor.
   `Ameaca -= dt / TempoParaEsvaziar`
3. **Ameaça chegou a 1** → muda para o modo `Alivio`. A criatura recebe a ordem de recuar para o bastidor, `EncontrosNoTrecho` aumenta em 1 e o tempo de alívio começa a contar.
4. **No alívio**, a criatura fica no bastidor, varrendo nós longe do jogador.
5. **Fim do alívio** → volta ao modo `Caca`. O diretor escolhe uma *dica*: posição do jogador + deslocamento aleatório de até `RaioDica`. A criatura sai pelo duto mais próximo dessa dica.
6. **Dica progressiva:** se a criatura passar muito tempo sem achar o jogador, `RaioDica` diminui. Assim, o jogador que se esconde bem ganha tempo, mas não fica seguro para sempre.
7. **Limite de encontros:** se `EncontrosNoTrecho >= MaxEncontros`, o alívio dura mais tempo. Isso evita esgotar o jogador.
8. **Scripts** de fase podem forçar o modo, zerar a ameaça ou trocar o perfil (por exemplo, em uma cena especial).

```mermaid
flowchart TB
    I((Início)) --> C
    C["<b>CAÇA</b><br/>Ameaça sobe com<br/>proximidade e visão"]
    A["<b>ALÍVIO</b><br/>Criatura no bastidor,<br/>ameaça desce"]
    C -->|"Ameaça chega a 1<br/>(encontros + 1)"| A
    C -.->|"Script força recuo"| A
    A -->|"Tempo de alívio acabou<br/>→ diretor gera nova dica"| C
```

### Perfis de dificuldade (sugestão inicial, ajuste nos testes)

| Parâmetro | Leve | Padrão | Intenso |
|---|---:|---:|---:|
| `TempoParaEncher` (s perto do jogador) | 25 | 18 | 12 |
| `TempoParaEsvaziar` (s) | 15 | 20 | 30 |
| `TempoAlivio` (s) | 60 | 40 | 25 |
| `MaxEncontros` por trecho | 2 | 3 | 5 |
| `RaioDicaInicial` (cm) | 3000 | 2000 | 1200 |
| `RaioDicaMinimo` (cm) | 1200 | 800 | 400 |

## 4. Criatura (micro)

### Prioridades da Behavior Tree (de cima para baixo, a primeira válida vence)

```mermaid
flowchart LR
    R["<b>Raiz: Selector</b><br/>de cima para baixo,<br/>a primeira válida vence"]
    R --> P0{"1. Script / cutscene?"} --> A0[Executa ação de script]
    R --> P1{"2. Atordoada por dano?"} --> A1[Recua alguns metros e pausa]
    R --> P2{"3. Diretor mandou recuar?"} --> A2[Vai ao duto mais próximo → bastidor]
    R --> P3{"4. Vê o jogador agora?"} --> A3[Perseguir → atacar se estiver ao alcance]
    R --> P4{"5. Viu há pouco /<br/>ouviu combate?"} --> A4[Vai à última posição vista → busca local]
    R --> P5{"6. Ouviu ruído /<br/>item suspeito?"} --> A5[Reagir → aproximar → inspecionar → buscar]
    R --> P6{"7. Tem dica do diretor?"} --> A6[Sai pelo duto perto da dica → busca sistemática]
    R --> P7["8. Fallback"] --> A7[Patrulha / varredura do bastidor]
```

### Memória dos sentidos

Cada estímulo guarda **tipo, posição, confiança e momento**. A confiança cai com o tempo. A criatura sempre age com base na *memória*, e não na posição real do jogador:

- **Visão:** confiança 1,0; vale como "atual" enquanto estiver vendo + 0,5 s.
- **Ruído de movimento:** 0,4–0,7, de acordo com o volume.
- **Ruído de combate / tiro:** 0,9.
- **Lanterna vista:** 0,6.
- **Dano / toque:** 1,0, e a direção vem do atacante.

### Investigação em etapas

```mermaid
flowchart LR
    E[Estímulo] --> R1[Reação: vira para o som, 1 a 2 s]
    R1 --> A1[Aproxima: rápido se confiança alta, lento se baixa]
    A1 --> C1[Perto do ponto: para e escuta]
    C1 --> B1[Busca local: EQS de esconderijos ao redor]
    B1 -->|nada encontrado| F[Marca área como já buscada]
    B1 -->|viu o jogador| P[Perseguir]
```

### Ataque

O ataque tem duas partes: **pré-condição** (o alvo está visível ou foi visto há pouco, existe caminho, a distância de rota é pequena e o alvo não está num esconderijo seguro) e **execução** (perseguir, atacar quando estiver no alcance e desistir quando perder a visão por X segundos, voltando à busca).

### Ameaça percebida (opcional)

Se o jogador tiver uma arma que espanta a criatura (fogo, luz forte):
- **Ameaçada e perto:** recua e tenta flanquear por um duto.
- **Ameaçada e longe:** espera fora da linha de visão.
- O recuo enche o `MedidorRecuo`. Quando ele chega ao máximo, a criatura vai para o bastidor.

## 5. Ordem de atualização

1. Os sentidos (AIPerception) atualizam a memória de estímulos.
2. O Diretor roda o tick (0,1 s): atualiza `Ameaca`, o modo e os temporizadores.
3. O Diretor escreve no Blackboard da criatura: `ModoDiretor`, `DeveRecuar`, `DicaRegiao`.
4. A Behavior Tree escolhe o ramo.
5. As tasks pedem movimento ou animação; falhas de caminho voltam como falha da task e a árvore escolhe outra coisa.

Veja o arquivo [CAMINHOS_BLUEPRINTS.md](CAMINHOS_BLUEPRINTS.md) para montar o sistema na Unreal.
