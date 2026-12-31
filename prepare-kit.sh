#!/bin/sh
# Run ONCE with internet (organisers), then copy the whole lab-kit folder to a USB stick.
set -e
docker pull alpine:3.21
docker build -t agent-sandbox .
docker save -o images/lab-images.tar alpine:3.21 agent-sandbox
echo "Done. images/lab-images.tar is ready: copy lab-kit/ to the USB stick."
chmod 644 images/lab-images.tar
