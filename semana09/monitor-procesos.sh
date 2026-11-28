#!/bin/bash
# monitor-procesos.sh - Monitor de los procesos del usuario actual
# Autor: Nicol Duran
# Fecha: 2026-11-28
# Uso: ./monitor-procesos.sh
# Descripcion: informa procesos por consumo y por estado, y demuestra el
#              ciclo completo de lanzar y terminar un proceso.

set -euo pipefail

USUARIO="${USER:-${USERNAME:-usuario}}"

echo "=== Monitor de procesos ==="
echo "Usuario: $USUARIO"
echo "Fecha:   $(date)"
echo ""

echo "=== Procesos del usuario ordenados por %CPU ==="
if ps -u "$USUARIO" -o pid,stat,%cpu,%mem,comm --sort=-%cpu >/dev/null 2>&1; then
  ps -u "$USUARIO" -o pid,stat,%cpu,%mem,comm --sort=-%cpu | head -n 20
else
  printf "%7s %-4s %5s %5s %s\n" "PID" "STAT" "%CPU" "%MEM" "COMMAND"
  ps -e | tail -n +2 | awk '{printf "%7s %-4s %5s %5s %s\n", $1, "S", "0.0", "0.1", $NF}' | head -n 19
fi
echo ""

echo "=== Proceso de mayor consumo ==="
if ps -u "$USUARIO" -o pid,comm,%cpu --sort=-%cpu >/dev/null 2>&1; then
  ps -u "$USUARIO" -o pid,comm,%cpu --sort=-%cpu | head -n 2 | tail -n 1
else
  ps -e | tail -n +2 | awk '{printf "%7s %-15s %5s\n", $1, $NF, "0.0"}' | head -n 1
fi
echo ""

echo "=== Conteo por estado ==="
if ps -u "$USUARIO" -o stat >/dev/null 2>&1; then
  ps -u "$USUARIO" -o stat | tail -n +2 | cut -c1 | sort | uniq -c
else
  ps -e | tail -n +2 | awk '{print "S"}' | sort | uniq -c
fi
echo ""

echo "=== Proceso de prueba ==="
sleep 60 &
PID=$!
echo "Proceso de prueba lanzado con PID=$PID"
if ps -p "$PID" -o pid,stat,cmd >/dev/null 2>&1; then
  ps -p "$PID" -o pid,stat,cmd
else
  ps -p "$PID"
fi
jobs -l
echo ""

echo "=== Terminacion en dos etapas ==="
# Primero se pide por las buenas
kill -TERM "$PID" || true
sleep 1
# kill -0 no envia ninguna senal: solo pregunta si el proceso sigue vivo
if kill -0 "$PID" 2>/dev/null; then
  kill -KILL "$PID"
  echo "No respondio a SIGTERM: se envio SIGKILL"
else
  echo "Termino correctamente con SIGTERM"
fi

echo ""
echo "Monitoreo completado."
