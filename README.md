# lean-petri-nets

Formalização em Lean 4 de Place/Transition Nets (Petri Nets), desenvolvida como
protótipo para uma futura contribuição ao [CSLib](https://github.com/leanprover/cslib).

Não é um fork do CSLib — é um pacote separado que depende dele via Lake, para
poder desenvolver e testar contra a árvore real da biblioteca antes de mover
o conteúdo para um fork de verdade. Veja [`CSLIB_CONTRIBUTION.md`](./CSLIB_CONTRIBUTION.md)
para o checklist de compliance e [`PROPOSAL.md`](./PROPOSAL.md) para o rascunho
de coordenação com os mantenedores do CSLib.

## Conteúdo

- `PetriNet/Basic.lean` — `Marking`, `PTNet`, `Enabled`, `fire`, `Reachable`.
- `PetriNet/Semantics.lean` — `PTNet.toLTS`, conectando ao framework `LTS` do
  CSLib, com prova de que `Reachable` coincide com `LTS.CanReach`.
- `PetriNetTests/PetriNet.lean` — testes concretos (`loopNet`, `transferNet`).
- `EOS/Basic.lean`, `EOS/Equivalence.lean` — formalização do Capítulo 4 da
  dissertação de mestrado (equivalência/bisimulação entre Elementary Object
  Systems sob semântica de referência e redes P/T), construída sobre
  `Cslib.PetriNet.PTNet`. Conteúdo da dissertação, **fora do escopo do PR**
  planejado para o CSLib (que fica só em `PetriNet/`/`PetriNetTests/`, ver
  `CSLIB_CONTRIBUTION.md`).

Sem `sorry`. Build limpo contra `cslib` na revisão `main`.

## Build

```
lake build PetriNet PetriNetTests EOS
```

## Status

Protótipo funcional, pré-coordenação com os mantenedores do CSLib (ver
`PROPOSAL.md`). Ainda não há PR aberto.
