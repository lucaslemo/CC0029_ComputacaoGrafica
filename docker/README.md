# Como rodar este projeto

Todo o ambiente (GCC, CMake, GLEW, GLFW, OpenGL/Mesa, glm, assimp) vive num container
Docker. Nada precisa ser instalado no host. As janelas OpenGL aparecem no desktop
via WSLg.

## Preparação (uma vez)

```sh
# na raiz do repositorio: worktree da branch Projeto (o projeto final)
git worktree add .worktrees/Projeto origin/Projeto

cd docker
docker compose build
docker compose run --rm cg build     # compila os tres programas
```

Os binarios ficam num volume Docker (`cg-build`), então só recompilam quando você
pede — as execuções seguintes começam na hora.

## Rodando

```sh
cd docker

# 1. Visualizador de imagens PGM/PPM (master, Codigo_01)
docker compose run --rm cg viewer
docker compose run --rm cg viewer Codigo_01/01_CodeBlocks/Aula_pratica_01/Images/rhino.ppm

# 2. Ray tracer: animação de duas esferas com sombra (master, Codigo_02)
docker compose run --rm cg raytracer

# 3. Projeto final: cena OpenGL com shaders e modelos .obj (branch Projeto)
docker compose run --rm cg projeto
```

Feche a janela para encerrar o programa.

## O que cada um faz

**`viewer`** — le um PGM/PPM e mostra numa janela. Sem argumento usa
`Images/lena_512x512-24-bits.ppm`. Caminhos podem ser relativos à raiz do repo.

**`raytracer`** — ray tracer em CPU. Renderiza 375 frames de 600x600 e depois os
exibe em loop como animação. **O render leva ~20s e consome ~3.6 GB de RAM antes da
janela abrir** — não está travado. O `-DCMAKE_BUILD_TYPE=Release` do entrypoint é
importante aqui; sem otimização a espera é de vários minutos.

**`projeto`** — cena 3D com dois personagens (Steve) e um chão texturizado, shaders
GLSL e trackball. Controles:

| Tecla | Ação |
|---|---|
| ↑ / ← / → | Steve 1: andar, girar |
| teclado numérico 8 | Steve 1: pular |
| W / A / D | Steve 2: andar, girar |
| Espaço | Steve 2: pular |
| Q / E | mover a cabeça |
| mouse | girar a câmera (trackball) |
| O / P | modo órbita / modo parado |
| I | resetar a câmera |
| Esc | sair |

## Detalhes da montagem

- **`shim/windows.h`** — `Codigo_02/.../src/raytracer.cpp:4` faz `#include <windows.h>`
  só para usar `Sleep()`. Em vez de editar o fonte original, o container fornece um
  `windows.h` falso que implementa `Sleep()` com `usleep()`, injetado via
  `-DCMAKE_CXX_FLAGS=-I/opt/shim`. Nenhum arquivo do repositorio foi modificado.
- **Build out-of-source** — os artefatos CMake commitados no repositorio apontam para
  `/home/aluno/Downloads/Pasta/...` e não funcionam. O entrypoint sempre configura de
  zero em `/build`, ignorando-os.
- **CWD do projeto final** — `main.cpp` carrega `Sources/shaders/*.glsl` e `Data/*.obj`
  com caminhos relativos, então o entrypoint faz `cd` na raiz do projeto antes de rodar.
- **`Codigo_01`** não tem arquivo de build (era projeto Code::Blocks, e `.cbp` está no
  `.gitignore`), então é compilado com `g++` direto.

## Se a janela não abrir

Descomente `LIBGL_ALWAYS_SOFTWARE: "1"` no `compose.yml` para forçar o renderizador
em software do Mesa, e remova a seção `devices:` (`/dev/dxg`) se a GPU do WSL não
estiver disponível. Para diagnosticar o OpenGL dentro do container:

```sh
docker compose run --rm cg glxinfo -B
```
