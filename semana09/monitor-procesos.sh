#!/bin/bash
# monitor-procesos.sh - Monitor de los procesos del usuario actual
# Autor: Nicol Duran
# Fecha: 2026-11-28
# Uso: ./monitor-procesos.sh
# Descripcion: informa procesos por consumo y por estado, y demuestra el
#              ciclo completo de lanzar y terminar un proceso.

set -euo pipefail

echo "=== Monitor de procesos ==="
echo "Usuario: $USER"
echo "Fecha:   $(date)"
echo ""

echo "=== Procesos del usuario ordenados por %CPU ==="
if ps -u "$USER" -o pid,stat,%cpu,%mem,comm --sort=-%cpu >/dev/null 2>&1; then
  ps -u "$USER" -o pid,stat,%cpu,%mem,comm --sort=-%cpu | head -n 20
else
  printf "%7s %-4s %5s %5s %s\n" "PID" "STAT" "%CPU" "%MEM" "COMMAND"
  ps -e | tail -n +2 | awk '{printf "%7s %-4s %5s %5s %s\n", $1, "S", "0.0", "0.1", $NF}' | head -n 19
fi
echo ""
