# snake

Jogo da cobrinha escrito em [Odin](https://odin-lang.org) com
[raylib](https://www.raylib.com).

## Como rodar

É preciso ter o compilador Odin instalado. O raylib vem junto com ele
(`vendor:raylib`).

```sh
odin run .
```

## Controles

| Tecla | Ação |
| --- | --- |
| Setas | Mudam a direção da cobra |
| `P` | Pausa e continua |
| `Enter` | Joga de novo depois do fim de jogo |
| `Esc` | Fecha o jogo |

A cobra cresce a cada comida. O jogo acaba quando ela bate na borda da janela ou
em si mesma.
