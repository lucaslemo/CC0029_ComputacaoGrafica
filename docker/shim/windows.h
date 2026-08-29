// Shim para compilar raytracer.cpp no Linux sem alterar o fonte original,
// que faz #include <windows.h> apenas para usar Sleep().
#pragma once

#include <unistd.h>

inline void Sleep(unsigned long ms) { usleep(ms * 1000); }
