#!/bin/bash

# CPU Temp
sensors | awk '/^Tctl:/ {print $2}' | tr -d '+°C'
