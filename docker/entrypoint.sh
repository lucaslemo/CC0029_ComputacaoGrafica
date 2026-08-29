#!/usr/bin/env bash
set -euo pipefail

RT_SRC=/projeto/Codigo_02/02_CodeBlocks/02_tracado_de_raios
VIEWER_SRC=/projeto/Codigo_01/01_CodeBlocks/Aula_pratica_01/main.cpp
DEFAULT_IMG=/projeto/Codigo_01/01_CodeBlocks/Aula_pratica_01/Images/lena_512x512-24-bits.ppm

# branch Projeto (projeto final), via git worktree em .worktrees/Projeto
FINAL_SRC=/projeto/.worktrees/Projeto/Projeto

RT_BUILD=/build/raytracer-build
RT_BIN="$RT_BUILD/raytracer"
VIEWER_BIN=/build/viewer
FINAL_BUILD=/build/projeto-build
FINAL_BIN="$FINAL_BUILD/glview"

build_raytracer() {
    echo ">> Compilando raytracer (Codigo_02)..."
    cmake -S "$RT_SRC" -B "$RT_BUILD" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_CXX_FLAGS="-I/opt/shim"
    cmake --build "$RT_BUILD" -j"$(nproc)"
}

build_viewer() {
    echo ">> Compilando viewer (Codigo_01)..."
    g++ -O2 -o "$VIEWER_BIN" "$VIEWER_SRC" -lGLEW -lglfw -lGL
}

build_final() {
    if [ ! -d "$FINAL_SRC" ]; then
        echo "ERRO: $FINAL_SRC nao existe." >&2
        echo "No host, crie o worktree da branch Projeto:" >&2
        echo "  git worktree add .worktrees/Projeto origin/Projeto" >&2
        exit 1
    fi
    echo ">> Compilando projeto final (branch Projeto)..."
    cmake -S "$FINAL_SRC" -B "$FINAL_BUILD" -DCMAKE_BUILD_TYPE=Release
    cmake --build "$FINAL_BUILD" -j"$(nproc)"
}

case "${1:-build}" in
    build)
        build_raytracer
        build_viewer
        build_final
        echo ">> Pronto. Use 'raytracer', 'viewer [imagem]' ou 'projeto'."
        ;;
    raytracer)
        [ -x "$RT_BIN" ] || build_raytracer
        echo ">> Renderizando 375 frames de 600x600 em CPU."
        echo ">> Isso leva de dezenas de segundos a alguns minutos ANTES da janela abrir. Nao esta travado."
        cd "$RT_BUILD"
        exec "$RT_BIN"
        ;;
    viewer)
        [ -x "$VIEWER_BIN" ] || build_viewer
        img="${2:-$DEFAULT_IMG}"
        # aceita caminho relativo ao repositorio
        [ -f "$img" ] || img="/projeto/$img"
        echo ">> Abrindo $img"
        exec "$VIEWER_BIN" "$img"
        ;;
    projeto)
        [ -x "$FINAL_BIN" ] || build_final
        # main.cpp carrega "Sources/shaders/*.glsl" e "Data/*.obj" com caminhos
        # relativos, entao o CWD tem que ser a raiz do projeto.
        cd "$FINAL_SRC"
        exec "$FINAL_BIN" "${@:2}"
        ;;
    *)
        exec "$@"
        ;;
esac
