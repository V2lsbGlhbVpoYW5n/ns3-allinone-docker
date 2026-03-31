# ns3-allinone-docker (ns-allinone-3.47)

This repository builds a Docker image containing **ns-allinone-3.47** using guidance from:

- https://www.nsnam.org/docs/installation/html/quick-start.html#installing-ns-3
- https://www.nsnam.org/docs/installation/html/linux.html
- https://www.nsnam.org/releases/ns-3-47/

## What this image does

- Uses Ubuntu 22.04 (compatible baseline for modern ns-3 releases)
- Uses a multi-stage build (separate builder and runtime stages)
- Installs required build tools in the builder stage (`g++`, `python3`, `cmake`, `ninja-build`, `git`)
- Installs Python binding dependency (`cppyy==3.5.0`)
- Downloads and extracts `ns-allinone-3.47.tar.bz2`
- Builds ns-3.47 with Python bindings enabled (without examples/tests for smaller output)
- Uses a non-root `ns3` user (required by the `./ns3` wrapper)

## Build locally

From this directory:

```bash
docker build -t ns3:3.47 .
```

## Run

```bash
docker run --rm -it ns3:3.47
```

Inside the container, you start in:

`/home/ns3/ns-allinone-3.47/ns-3.47`

## GitHub CI files

- [.github/workflows/ci.yml](.github/workflows/ci.yml)
- [.github/workflows/publish.yml](.github/workflows/publish.yml)
- [.dockerignore](.dockerignore)

## Notes

- `ns-allinone-3.47` includes the main `ns-3.47` release plus contributed modules published with the allinone bundle.
- Optional modules may require additional system packages depending on what you plan to enable.
- Python bindings for ns-3.47 rely on `cppyy`, as documented in the ns-3 Linux installation guide.

```
 Modules configured to be built:
 antenna                   aodv                      applications              
 aqm-eval-suite            bridge                    buildings                 
 config-store              core                      csma                      
 csma-layout               dsdv                      dsr                       
 energy                    fd-net-device             flow-monitor              
 internet                  internet-apps             lorawan                   
 lr-wpan                   lte                       mesh                      
 mobility                  netanim                   netsimulyzer              
 network                   nix-vector-routing        nr                        
 olsr                      point-to-point            point-to-point-layout     
 propagation               sip                       sixlowpan                 
 spectrum                  stats                     tap-bridge                
 topology-read             traffic-control           uan                       
 virtual-net-device        visualizer                vr-app                    
 wban                      wifi                      wimax                     
 zigbee                    first-order-buildings-aware-path-loss
 
 
 Modules that cannot be built:
 ai                        brite                     click                     
 defiance                  mpi                       openflow                  
 oran                      quantum                   test                      
 uart-net-device           zero-trust-iot
```


## License

- This repository (container build scripts/workflows) is licensed under [MIT](LICENSE).
- The software included in the image (e.g., `ns-allinone-3.47`, including ns-3 and contributed modules) keeps its **own upstream licenses**.
- Review upstream license files inside the extracted source tree (such as `LICENSE`, `COPYING`, and module-specific license files) before redistribution.
