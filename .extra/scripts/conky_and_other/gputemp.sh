sensors | awk '/amdgpu-pci-0300/{f=1} f && /edge:/ {print $2; exit}' | tr -d '+°C'
