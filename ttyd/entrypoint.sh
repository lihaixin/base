#!/bin/sh
runfile.sh &

_term() {
  echo "Caught termination signal, shutting down..."
  pkill -TERM runfile.sh
  pkill -TERM ttyd
  exit 0
}
trap _term SIGTERM SIGINT

while true; do
  sleep infinity & wait $!
done
