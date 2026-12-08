# Caminhos das Blueprints — Sistema de Perseguição (UE5)

Tudo fica dentro de `Content/IA/Perseguidor/`. Funciona só com Blueprints (sem C++) na UE 5.3+.

## 1. Estrutura de pastas

```text
Content/IA/Perseguidor/
├── Dados/
│   ├── E_ModoDiretor            (Enum)
│   ├── E_TipoEstimulo           (Enum)
│   ├── S_Estimulo               (Struct)
│   ├── PDA_PerfilTensao         (Primary Data Asset - classe)
│   ├── DA_Perfil_Leve           (Data Asset)
│   ├── DA_Perfil_Padrao         (Data Asset)
│   └── DA_Perfil_Intenso        (Data Asset)
├── Diretor/
│   ├── AC_DiretorTensao         (Actor Component, vai no GameMode)
│   └── BPI_Diretor              (Blueprint Interface)
├── Criatura/
│   ├── BP_Criatura              (Character)
│   ├── BP_AIC_Criatura          (AIController)
│   ├── AC_MemoriaSentidos       (Actor Component)
│   └── ABP_Criatura             (Animation Blueprint)
├── Arvore/
│   ├── BB_Criatura              (Blackboard)
│   ├── BT_Criatura              (Behavior Tree)
│   ├── Tasks/
│   │   ├── BTT_IrParaDuto
│   │   ├── BTT_TransitoBastidor
│   │   ├── BTT_VarrerBastidor
│   │   ├── BTT_ReagirEstimulo
│   │   ├── BTT_BuscaLocal
│   │   ├── BTT_Atacar
│   │   └── BTT_Recuar
│   ├── Services/
│   │   ├── BTS_LerMemoria
│   │   └── BTS_DistanciaRota
│   └── Decorators/
│       └── BTD_ConfiancaMinima
├── EQS/
│   ├── EQS_PontosDeBusca
│   ├── EQS_DutoMaisProximo
│   └── EQS_NoBastidorLonge
└── Mundo/
    ├── BP_Duto                  (Actor: entrada/saída do bastidor)
    ├── BP_NoBastidor            (Actor: ponto de varredura escondido)
    ├── BP_VolumeSeguro          (Actor: sala segura, a ameaça não sobe)
    └── BP_Esconderijo           (Actor: armário, mesa)
```

---

## 2. Dados

### `E_ModoDiretor`
`Caca`, `Alivio`

### `E_TipoEstimulo`
`Visao`, `RuidoMovimento`, `RuidoCombate`, `Lanterna`, `Dano`, `Toque`, `DicaDiretor`

### `S_Estimulo`
| Campo | Tipo |
|---|---|
| Tipo | E_TipoEstimulo |
| Posicao | Vector |
| Confianca | Float (0–1) |
| Momento | Float (Game Time em s) |
| JaBuscado | Boolean |

### `PDA_PerfilTensao` (Primary Data Asset)
Variáveis (todas *Instance Editable*): `TempoParaEncher`, `TempoParaEsvaziar`, `TempoAlivio`, `MaxEncontros` (int), `RaioDicaInicial`, `RaioDicaMinimo`, `ReducaoDicaPorMinuto`, `RaioProximidade` (padrão 1500 cm).
Crie os três `DA_Perfil_*` com os valores da tabela do README.

---

## 3. Diretor — `Diretor/AC_DiretorTensao`

**Onde vai:** adicione ao seu `BP_GameMode`. Assim, ele existe uma vez por fase.

### Variáveis
| Nome | Tipo | Padrão |
|---|---|---|
| Perfil | PDA_PerfilTensao (ref) | DA_Perfil_Padrao |
| Ameaca | Float | 0 |
| Modo | E_ModoDiretor | Caca |
| TempoAlivioRestante | Float | 0 |
| EncontrosNoTrecho | Integer | 0 |
| RaioDicaAtual | Float | = RaioDicaInicial |
| TempoSemEncontrar | Float | 0 |
| Criatura | BP_Criatura (ref) | — |
| Jogador | Pawn (ref) | — |

### Event BeginPlay
```
BeginPlay
 → Get Player Pawn (0) → set Jogador
 → Get Actor Of Class (BP_Criatura) → set Criatura
 → Set Timer by Function Name ("TickDiretor", Time 0.1, Looping ✔)
```

### Função `TickDiretor` (dt = 0.1)
```
Branch (Modo == Caca)
 ├─ TRUE:
 │   Distancia = Vector Distance(Jogador, Criatura)
 │   PertoE = Distancia < Perfil.RaioProximidade AND Criatura.NoBastidor == false
 │   Branch (PertoE AND NOT Jogador em BP_VolumeSeguro)
 │     TRUE → fator = Select(Criatura.VendoJogador ? 2.0 : 1.0)
 │            Ameaca = Clamp(Ameaca + 0.1 / Perfil.TempoParaEncher * fator, 0, 1)
 │            TempoSemEncontrar = 0
 │     FALSE→ Ameaca = Clamp(Ameaca - 0.1 / Perfil.TempoParaEsvaziar, 0, 1)
 │            TempoSemEncontrar += 0.1
 │            RaioDicaAtual = Max(Perfil.RaioDicaMinimo,
 │                 RaioDicaInicial - TempoSemEncontrar/60 * ReducaoDicaPorMinuto)
 │   Branch (Ameaca >= 1) → chama IniciarAlivio
 └─ FALSE (Alivio):
     Ameaca = Clamp(Ameaca - 0.1 / Perfil.TempoParaEsvaziar, 0, 1)
     TempoAlivioRestante -= 0.1
     Branch (TempoAlivioRestante <= 0) → chama IniciarCaca
```

### Função `IniciarAlivio`
```
Modo = Alivio
EncontrosNoTrecho += 1
TempoAlivioRestante = Perfil.TempoAlivio
   × Select(EncontrosNoTrecho >= Perfil.MaxEncontros ? 2.0 : 1.0)
Criatura → AIController → Blackboard: Set Value as Bool ("DeveRecuar", true)
Set Value as Enum ("ModoDiretor", Alivio)
```

### Função `IniciarCaca`
```
Modo = Caca
Ameaca = 0
TempoSemEncontrar = 0
RaioDicaAtual = Perfil.RaioDicaInicial
Dica = Get Random Reachable Point In Radius (Origem: Jogador.Location, Raio: RaioDicaAtual)
Blackboard: Set Bool ("DeveRecuar", false)
            Set Vector ("DicaRegiao", Dica)
            Set Enum ("ModoDiretor", Caca)
```

### Função pública `AtualizarDica` (chamada pela criatura quando ela termina uma busca sem sucesso)
Recalcula `Dica` com o `RaioDicaAtual` (que já está menor) e grava em `DicaRegiao`.

### Eventos de script (para a Level Blueprint)
- `ForcarAlivio()` → chama IniciarAlivio sem somar encontro.
- `ForcarCaca()` → chama IniciarCaca.
- `TrocarPerfil(NovoPerfil)` → set Perfil.
- `NovoTrecho()` → EncontrosNoTrecho = 0.

---

## 4. Criatura

### `Criatura/BP_Criatura` (Character)
- Componentes: `CharacterMovement` (Max Walk Speed: 150 lento / 350 rápido / 600 perseguição), `AC_MemoriaSentidos`.
- Class Defaults → **AI Controller Class:** `BP_AIC_Criatura`; **Auto Possess AI:** Placed in World or Spawned.
- Variáveis: `NoBastidor` (bool), `VendoJogador` (bool), `MedidorRecuo` (float).
- Função `DefinirVelocidade(Modo)` → Lento / Rapido / Perseguicao.

### `Criatura/BP_AIC_Criatura` (AIController)
- Componente **AIPerception**:
  - *AI Sight config:* Raio 2500, Perder visão 3000, Ângulo periférico 70°, detectar Neutros ✔ e Inimigos ✔.
  - *AI Hearing config:* Alcance 3000.
  - *AI Damage config.*
  - *AI Touch config.*
- `OnPossess` → **Run Behavior Tree** (`BT_Criatura`).
- `On Target Perception Updated (Actor, Stimulus)` → monte um `S_Estimulo` e chame `AC_MemoriaSentidos.Registrar`:
  - Sentido = Sight e sucesso → Tipo Visao, Confianca 1, `BP_Criatura.VendoJogador = true`.
  - Sight perdido → `VendoJogador = false` (a memória continua com a última posição).
  - Hearing → use **Tag** do ruído: `"Passo"` → RuidoMovimento (Confianca = Loudness × 0.7), `"Tiro"` → RuidoCombate (0.9).
  - Damage → Dano (1.0, posição do instigador).

> **Para o jogador fazer barulho:** no BP do jogador, use **Report Noise Event** (Loudness 0.3 andando agachado, 0.6 andando, 1.0 correndo / derrubando objeto, Tag "Passo"). O jogador precisa de um componente **AIPerceptionStimuliSource** com Sight e Hearing registrados.

### `Criatura/AC_MemoriaSentidos`
- Variável `Memoria` (Array de S_Estimulo, máximo 8).
- `Registrar(Estimulo)` → substitui o estímulo do mesmo tipo se estiver a menos de 300 cm; se não, adiciona.
- `Envelhecer(dt)` (Timer 0.25 s) → `Confianca -= dt / 20` (visão: `dt / 8`); remove quando ≤ 0.
- `MelhorEstimulo()` → retorna o de maior `Confianca`, ignorando os que têm `JaBuscado`.

---

## 5. Blackboard — `Arvore/BB_Criatura`

| Chave | Tipo |
|---|---|
| Alvo | Object (Actor) |
| VendoAlvo | Bool |
| UltimaPosicaoVista | Vector |
| TempoDesdeVisto | Float |
| EstimuloPos | Vector |
| EstimuloConfianca | Float |
| ModoDiretor | Enum (E_ModoDiretor) |
| DeveRecuar | Bool |
| DicaRegiao | Vector |
| DutoAlvo | Object (BP_Duto) |
| NoBastidor | Bool |
| Atordoada | Bool |
| ScriptAtivo | Bool |
| DistanciaRota | Float |

---

## 6. Behavior Tree — `Arvore/BT_Criatura`

Services na **raiz**: `BTS_LerMemoria` (0.2 s) e `BTS_DistanciaRota` (0.5 s).

```text
ROOT
└── Selector "Prioridades"
    ├── [Deco: Blackboard ScriptAtivo is Set]            (Observer aborts: Both)
    │   └── Wait (script controla a criatura)
    ├── [Deco: Atordoada is Set]                         (aborts: Both)
    │   └── Sequence → BTT_Recuar (400 cm) → Wait 1.5
    ├── [Deco: DeveRecuar is Set]                        (aborts: Lower Priority)
    │   └── Sequence "Ir para o bastidor"
    │       ├── Run EQS EQS_DutoMaisProximo → DutoAlvo
    │       ├── BTT_IrParaDuto (velocidade Rapido)
    │       ├── BTT_TransitoBastidor (entrar)
    │       └── Loop infinito: BTT_VarrerBastidor → Wait 3–6 s
    ├── [Deco: VendoAlvo is Set]                         (aborts: Lower Priority)
    │   └── Selector "Caçar"
    │       ├── [Deco: DistanciaRota < 180] → BTT_Atacar
    │       └── Move To Alvo (velocidade Perseguicao, Acceptable 150)
    ├── [Deco: TempoDesdeVisto < 8]                      (aborts: Lower Priority)
    │   └── Sequence "Perdeu de vista"
    │       ├── Move To UltimaPosicaoVista (Rapido)
    │       └── BTT_BuscaLocal (raio 800, 3 pontos)
    ├── [Deco: BTD_ConfiancaMinima ≥ 0.3]                (aborts: Lower Priority)
    │   └── Sequence "Investigar"
    │       ├── BTT_ReagirEstimulo (vira, toca som, 1–2 s)
    │       ├── Move To EstimuloPos (Rapido se confiança > 0.6, senão Lento)
    │       ├── Wait 2 (escutando)
    │       └── BTT_BuscaLocal (raio 600, 2 pontos)
    ├── [Deco: NoBastidor is Set AND ModoDiretor == Caca]
    │   └── Sequence "Emergir"
    │       ├── Run EQS EQS_DutoMaisProximo (contexto: DicaRegiao) → DutoAlvo
    │       └── BTT_TransitoBastidor (sair)
    └── Sequence "Busca sistemática (fallback)"
        ├── Move To DicaRegiao (Lento)
        ├── BTT_BuscaLocal (raio 1200, 4 pontos)
        └── chama Diretor.AtualizarDica
```

**Importante:** em cada decorator de Blackboard, use **Observer aborts** como mostrado. É isso que faz a criatura largar a busca na hora em que vê o jogador.

---

## 7. Tasks, Services e Decorators

| Asset | O que faz |
|---|---|
| `BTT_IrParaDuto` | AI Move To (DutoAlvo.PontoEntrada). Falha se não houver caminho. |
| `BTT_TransitoBastidor` | Param *Entrar/Sair*. Entrar: toca animação no duto, esconde o mesh, desliga a colisão, NoBastidor = true, teleporta para `DutoAlvo.PontoInterno`. Sair: espera o **tempo de viagem** (distância ÷ 400 cm/s; som de batidas no duto durante o trajeto), teleporta para o `PontoSaida` do duto, mostra o mesh, NoBastidor = false. |
| `BTT_VarrerBastidor` | Usa EQS_NoBastidorLonge (nó longe do jogador), espera o tempo de viagem e atualiza a posição oculta. Toca um som de duto de vez em quando para o jogador sentir que ela está por perto. |
| `BTT_ReagirEstimulo` | Rotaciona para EstimuloPos, toca animação/grito, Finish Success após 1–2 s. |
| `BTT_BuscaLocal` | Roda EQS_PontosDeBusca ao redor da posição, visita N pontos, olha para dentro de BP_Esconderijo próximos e marca o estímulo como `JaBuscado`. |
| `BTT_Atacar` | Para, vira para o alvo, toca montage de ataque e aplica dano ou morte via interface. Ao terminar, aumenta Ameaça do diretor (opcional). |
| `BTT_Recuar` | Move para um ponto a X cm na direção oposta ao jogador. Soma `MedidorRecuo`; se ≥ 1, set DeveRecuar = true. |
| `BTS_LerMemoria` | Pega `MelhorEstimulo()` e grava EstimuloPos/Confianca; atualiza VendoAlvo, UltimaPosicaoVista, TempoDesdeVisto e NoBastidor. |
| `BTS_DistanciaRota` | `Find Path to Location Synchronously` → Get Path Length → DistanciaRota (usa o caminho real, não a linha reta). |
| `BTD_ConfiancaMinima` | Perform Condition Check: EstimuloConfianca ≥ Limite (variável editável). |

---

## 8. EQS

| Query | Gerador | Testes |
|---|---|---|
| `EQS_PontosDeBusca` | Points: Donut ao redor do Querier (raio interno 200, externo = parâmetro) | Pathfinding (alcançável), Trace (não visível da posição atual = lugares "escondidos"), Distance (preferir perto), Random |
| `EQS_DutoMaisProximo` | Actors of Class: BP_Duto | Distance até o contexto (Querier ou DicaRegiao), preferir menor; Dot product para evitar duto bem na frente da câmera do jogador |
| `EQS_NoBastidorLonge` | Actors of Class: BP_NoBastidor | Distance até o jogador ≥ 2500; Random |

Para usar `DicaRegiao` como contexto, crie `EnvQueryContext_Dica` (Blueprint), que lê a chave do Blackboard.

---

## 9. Atores do mundo

### `Mundo/BP_Duto`
- Componentes: `PontoEntrada` (Scene, no palco), `PontoSaida` (Scene, no palco, pode ser igual), `PontoInterno` (Scene, escondido fora do mapa ou dentro da parede), mesh da grade, `AudioComponent` para batidas.
- Coloque um a cada 15–25 m nas áreas jogáveis.

### `Mundo/BP_NoBastidor`
- Só um Billboard no editor. Distribua pelos dutos para a criatura "andar" por eles.

### `Mundo/BP_VolumeSeguro`
- Box Collision. No overlap, avisa o diretor (via `BPI_Diretor`) que o jogador está seguro. A ameaça não sobe lá, e o diretor nunca coloca a dica dentro dele.

### `Mundo/BP_Esconderijo`
- Interface `EstaOcupado`. A criatura pode checar o esconderijo durante a busca local; se `Confianca ≥ 0.8` naquele ponto, ela abre o esconderijo e encontra o jogador.

---

## 10. Checklist de montagem

1. Coloque um **NavMeshBoundsVolume** cobrindo a fase e aperte **P** para ver a navegação.
2. Crie os Dados (seção 2) e os três perfis.
3. Adicione `AC_DiretorTensao` ao GameMode e escolha o perfil.
4. Monte `BP_Criatura` + `BP_AIC_Criatura` + Perception.
5. No jogador: `AIPerceptionStimuliSource` + `Report Noise Event` nos passos e ações.
6. Monte `BB_Criatura` e depois `BT_Criatura` na ordem da seção 6.
7. Espalhe `BP_Duto`, `BP_NoBastidor`, `BP_Esconderijo` e `BP_VolumeSeguro` no mapa.
8. **Depuração:** tecla `'` (apóstrofo) no PIE abre o Gameplay Debugger (BT, Perception, EQS). Mostre a `Ameaca` e o `Modo` do diretor com um Print String ou um widget.

## 11. Ajuste fino

- Se a criatura parecer "trapaceira", aumente `RaioDicaInicial` e diminua a velocidade com que a dica encolhe.
- Se estiver fácil demais, diminua `TempoAlivio` e aumente `MaxEncontros`.
- Se ela ficar presa no bastidor, verifique se o EQS do duto encontra pelo menos um duto alcançável perto da dica.
