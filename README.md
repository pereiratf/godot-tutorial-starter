# Projeto base do curso (v2 · Godot 4.8 · C#)

Baixe e abra este projeto antes do Módulo 02. Ele precisa do **Godot 4.8 .NET** e do **.NET 10 SDK**.

O jogo é feito com nodes 3D, mas jogado como 2D: o jogador só se move em **X** (horizontal) e **Y** (vertical). O eixo **Z** (profundidade) fica travado em 0.

## O que já vem pronto

- **`Scenes/Player/player.tscn`**: o personagem (`CharacterBody3D` com o Z travado + `CollisionShape3D` + o manequim animado). Ainda **sem script**: você escreve o `Player.cs` no Módulo 02.
- **`Scenes/World/mapa_1.tscn`**: a primeira fase, com o terreno em `GridMap`, plataformas flutuantes, luz, céu e uma câmera fixa (a câmera que segue o jogador vem no Módulo 03).
- **`Scenes/World/terreno.meshlib`** e **`terreno_fonte.tscn`**: os blocos que o `GridMap` usa, e a cena de onde eles vieram.
- **`Scenes/Props/`**: objetos prontos só com o visual (diamante, coração, espinhos, mola, bandeira...). Você dá comportamento a eles no Módulo 04.

## Cores da fase

| Cor | Significa |
|---|---|
| Azul | terreno: pode pisar |
| Amarelo | coletável: pegue |
| Vermelho | perigo: evite |
| Verde | interativo: faz alguma coisa |

## Créditos

Modelos 3D: **KayKit** (Platformer Pack e Character Animations), de Kay Lousberg, [kaylousberg.com](https://kaylousberg.com). Licença CC0 (`Assets/KayKit/LICENSE.txt`).
