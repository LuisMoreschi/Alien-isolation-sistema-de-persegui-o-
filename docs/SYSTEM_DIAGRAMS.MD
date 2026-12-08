# System Diagrams

These diagrams distinguish recovered behavior from clean-room abstraction. Solid labels name shipped or directly recovered concepts; “host” and public interface names are generalized design terms.

## Two-layer control loop

```mermaid
flowchart TB
    WS[Player and world snapshot] --> MM[Menace manager fixed update]
    AC[Effective AlienConfig<br/>base plus modifier] --> MM
    LS[Cathode level scripts] -->|mode, progression, reset, profile| MM
    MM --> MC[Menace candidate and opportunity]
    MC --> MOT[Alien motivation and role state]
    PER[Visual, sound, touch, damage,<br/>light and remembered stimuli] --> BT[alien_behave selector]
    NAV[Routing distance, vents,<br/>backstage nodes and feasibility] --> BT
    MOT --> BT
    BT --> ACT[Search, stalk, threat,<br/>ambush, attack, retreat]
    ACT --> WS
```

The diagram does not assert a single direct function call from the menace manager into `alien_behave`. It shows the evidence-backed responsibility boundary and the shared game state through which the layers interact.

## Recovered menace cycle

```mermaid
stateDiagram-v2
    [*] --> Aggressive: reset/start helper
    Normal --> Aggressive: threshold/candidate or SetAggressive
    Aggressive --> Normal: controller completes
    Normal --> Normal: accumulate progression
    Aggressive --> Aggressive: update sweep/controller
    Aggressive --> Normal: increment menace_count
    Normal --> Aggressive: quota/event starts fresh cycle
```

The 2026-07-31 Survivor Mode trace observes `Aggressive → Normal`, `Normal → Aggressive`, and a second `Aggressive → Normal`, with menace count advancing from zero to two.

## Menace update sequence

```mermaid
sequenceDiagram
    participant Game as Game fixed update
    participant MM as Menace manager
    participant CFG as Effective config
    participant C as Candidate/controller
    participant BT as Alien behavior state
    Game->>MM: fixed update
    MM->>MM: validate player/context eligibility
    MM->>C: resolve viable menace candidate
    MM->>CFG: get fill seconds and limits
    MM->>MM: delta=(1-progress)/(fill_seconds*60)
    MM->>C: AdvanceAndComplete(delta)
    alt controller completes while aggressive
        MM->>MM: menace_count++ and mode=normal
        MM->>C: initialize normal controller
    else normal threshold becomes eligible
        MM->>MM: mode=aggressive
        MM->>C: initialize aggressive controller
    end
    MM-->>BT: updated opportunity/mode/shared state
```

## Micro-brain selection

```mermaid
flowchart TD
    ROOT[alien_behave linear selector] --> LIFE[Lifecycle and exceptional control]
    ROOT --> DM[Despawn / cinematic / damage]
    ROOT --> BA[Breakout / ambush]
    ROOT --> TA[Threat aware]
    ROOT --> AT[Attack precondition + attack core]
    ROOT --> SR[Suspect target response]
    ROOT --> PH[Player hiding]
    ROOT --> SI[Suspicious item high/medium/low]
    ROOT --> SS[Systematic and general search]
    ROOT --> ST[Stalk / backstage stalk]
    AT --> CH[Chase]
    AT --> GR[Grapple or attack]
    AT --> VF[Flanked vent attack]
    TA --> FL[Flame response]
    TA --> VR[Visual retention/loss]
    TA --> DS[Distance and aimed-weapon branches]
    SI --> AP[Approach and inspect]
    AP --> SS
```

## Frontstage/backstage topology

```mermaid
flowchart LR
    B[Backstage staging] --> SW[Area sweep / stalk]
    SW --> BN[Backstage node selection]
    BN --> VI[Vent or approved ingress]
    VI --> F[Frontstage navigation]
    F --> S[Local sense/search behavior]
    S --> A[Threat or attack]
    A --> W[Withdraw / retreat]
    W --> VI
    VI --> B
```

The shipped XML explicitly names vent traversal; this diagram therefore avoids claiming arbitrary teleportation.

## Recovered manager field slice

```text
MenaceManager +0x000 ...
    +0x19C  polymorphic controller/state
    +0x1AC  polymorphic controller/state
    +0x1BC  polymorphic controller/state
    +0x1E0  subordinate accumulator/controller pointer
    +0x1E4  mode (0 normal, 1 aggressive)
    +0x1F2  enabled/processing byte
    +0x1F3  candidate latch
    +0x1F4  maximum-reached/eligibility latch
    +0x1F5  completed menace count
    +0x1F6  event quota progress
    +0x1F7  randomized/event quota target
```

Names for unresolved polymorphic members are intentionally role-based rather than invented class symbols.
