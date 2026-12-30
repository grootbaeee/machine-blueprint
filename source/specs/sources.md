# Sources for gpus.txt

Collected on 30 December 2026. Test the table with `sh check.sh`; show the line for one device with `sh check.sh "Tesla P40"`.

## Reading the table

Format: `pattern|memory GB/s|architecture|fast formats|formats it lacks|newest CUDA toolkit|short note|memory GB`. The first matching line wins.

- **GB/s** is the maker's peak figure for one GPU. On a card with two GPUs, each one has its own memory.
- **Fast** means full speed or special hardware. **Lacks** means no hardware support. A format in neither column works slowly or could not be confirmed, for example FP16 on GTX 10 cards, which runs at 1/64 speed.
- **INT8 under "lacks"** means there is no special 8-bit instruction. Quantised models (Q8, Q4) still run, because programs convert them to FP16 or FP32 first.
- **CUDA** is the newest toolkit that can still build programs for the chip. Toolkit 13 dropped Maxwell, Pascal and Volta; toolkit 12 dropped Kepler.
- **Memory GB** is empty for Apple chips and where the size could not be confirmed.
- **Laptop versions**: `[lme][aom][bpx][-ite][loqd]` matches the words laptop, mobile, max-q and embedded. A pattern cannot contain `|`, because that separates the fields.
- **Linux names**: `lspci` gives several AMD cards one shared name, such as "Radeon RX 7900 XT/7900 XTX/7900 GRE/7900M". Those lines hold the slowest card of the group and the note gives the range.

### Same name, different speed

The table holds the lower figure. If the script knows the memory size, it can choose the right one:

| Reported name | Memory | Real GB/s | In the table |
|---|---|---|---|
| GeForce RTX 3060 | 12 GB (the common one) | 360 | 240 (8 GB) |
| GeForce RTX 3080 | 12 GB | 912 | 760.3 (10 GB) |
| GeForce RTX 3050 | 8 GB | 224 | 168 (6 GB) |
| GeForce GTX 1050 | 2 GB | 112 | 84.1 (3 GB) |
| Intel Arc A770 | 16 GB | 560 | 512 (8 GB) |
| Radeon RX 9050 | 8 GB | 288 | 144 (4 GB) |
| Radeon RX 6750 GRE | 12 GB | 384 | 320 (10 GB) |
| Tesla P100, no size in the name | 16 GB | 732 | 549 (12 GB) |
| A100, no size in the name | 80 GB | 1935 to 2039 | 1555 (40 GB) |
| Apple M6 | 24 or 32 GB | 170 | 153.6 (16 GB) |

Memory size does not help for the Apple M3 Max, M4 Max and M5 Max (count the GPU cores, see the note), the GTX 1080 (320 or 352), the RTX 4070 (480 or 504), the RTX 3060 Ti (448 or 608), the GTX 1650 (128 or 192) and laptop chips.

## Where the numbers came from

| Family | Page |
|---|---|
| Apple M1 to M6, A18 Pro | https://en.wikipedia.org/wiki/Apple_silicon and https://en.wikipedia.org/wiki/Apple_M6 |
| Apple M4 Pro, M4 Max | https://www.apple.com/newsroom/2024/10/apple-introduces-m4-pro-and-m4-max/ |
| Apple M5 | https://www.apple.com/newsroom/2025/10/apple-unleashes-m5-the-next-big-leap-in-ai-performance-for-apple-silicon/ |
| Apple M5 Pro, M5 Max | https://www.apple.com/newsroom/2026/03/apple-debuts-m5-pro-and-m5-max-to-supercharge-the-most-demanding-pro-workflows/ |
| Apple M6, M5 Ultra | https://www.apple.com/newsroom/2026/08/apple-introduces-m6-and-m5-ultra-for-a-big-leap-in-performance-and-ai-compute/ |
| GeForce GTX 10, GTX 16, RTX 20 to 50, Titan | https://en.wikipedia.org/wiki/List_of_Nvidia_graphics_processing_units and the pages GeForce_RTX_20_series, GeForce_RTX_30_series, GeForce_RTX_40_series, GeForce_RTX_50_series |
| Tesla and data-centre cards | https://en.wikipedia.org/wiki/Nvidia_Tesla |
| V100, V100S | https://images.nvidia.com/content/technologies/volta/pdf/volta-v100-datasheet-update-us-1165301-r5.pdf |
| A100, H100, H200, L4, L40S, A40 | https://www.nvidia.com/en-us/data-center/ followed by a100/, h100/, h200/, l4/, l40s/, a40/ |
| A2, A10, A30 | https://www.nvidia.com/en-us/data-center/products/ followed by a2/, a10-gpu/, a30-gpu/ |
| DGX Spark (GB10), DGX Station | https://www.nvidia.com/en-us/products/workstations/dgx-spark/ and dgx-station/ |
| RTX Spark | https://en.wikipedia.org/wiki/Nvidia_RTX_Spark |
| RTX PRO Blackwell desktop cards | https://www.nvidia.com/en-us/products/workstations/professional-desktop-gpus/ (one page per card) |
| RTX PRO 6000 and 4500 Server Edition | https://www.nvidia.com/en-us/data-center/ followed by rtx-pro-6000-blackwell-server-edition/, rtx-pro-4500-blackwell-server-edition/ |
| RTX A series, RTX Ada desktop cards | https://en.wikipedia.org/wiki/Quadro and NVIDIA's datasheets, `nvidia-rtx-NAME-datasheet.pdf` in https://www.nvidia.com/content/dam/en-zz/Solutions/products/workstations/ |
| Quadro and laptop workstation chips | https://en.wikipedia.org/wiki/List_of_Nvidia_graphics_processing_units and https://en.wikipedia.org/wiki/Quadro |
| Radeon Pro (Macs and workstations) | https://en.wikipedia.org/wiki/Radeon_Pro and https://en.wikipedia.org/wiki/List_of_AMD_graphics_processing_units |
| Radeon RX | https://en.wikipedia.org/wiki/List_of_AMD_graphics_processing_units |
| RX 9070 XT, Radeon AI PRO R9700, MI300X, MI355X | the product pages on https://www.amd.com/en/products/ |
| AMD Instinct | https://en.wikipedia.org/wiki/AMD_Instinct |
| Intel Arc, Arc Pro | https://en.wikipedia.org/wiki/Intel_Arc |

**CUDA column:** https://docs.nvidia.com/cuda/cuda-toolkit-release-notes/index.html (13.5 Update 1), https://developer.nvidia.com/cuda-toolkit-archive and https://en.wikipedia.org/wiki/CUDA

**Number formats**

- NVIDIA: https://docs.nvidia.com/cuda/parallel-thread-execution/index.html and https://docs.nvidia.com/cuda/cublas/index.html
- AMD: https://llvm.org/docs/AMDGPUUsage.html, LLVM's AMDGPU feature files on GitHub, and the AMD product pages above
- Intel: https://raw.githubusercontent.com/intel/llvm/sycl/sycl/doc/extensions/experimental/sycl_ext_matrix/sycl_ext_oneapi_matrix.asciidoc
- Apple: https://developer.apple.com/metal/Metal-Feature-Set-Tables.pdf, Apple tech talks 111431 and 111432, and https://github.com/philipturner/metal-benchmarks

**Device names:** https://pci-ids.ucw.cz/v2.2/pci.ids and the "Supported NVIDIA GPU Products" lists for drivers 580.95.05 and 620.85.02 on https://download.nvidia.com/XFree86/Linux-x86_64/

**TechPowerUp was not used.** Its site blocks automated visits, and downloading a copy of its database from GitHub was refused by the permission check on this PC.

## Where sources disagreed

| Chip | Figures found | Used, and why |
|---|---|---|
| RTX 3060 12 GB / 8 GB | Wikipedia's big list: 336 / 224 | 360 / 240: 15 Gbps memory on 192 / 128 bits, as on its RTX 30 page |
| H200 | Wikipedia 3360, NVIDIA 4800 | 4800, the maker's figure |
| RTX 2080 laptop | 384 and 448 | 448, from the RTX 20 page |
| RTX 2070 Max-Q | 384 and 448 | 384, the lower one |
| RTX 2070 Super Max-Q | 352 and 448 | 352, the lower one |
| GTX 1650 Max-Q | 112 and 128 | 112, the lower one |
| Quadro GP100 | 720 and 732 | 720, the lower one |

## Not confirmed

**Left out of the table:** A10G, A10M, A100X, A800, H20, H800, GH200, GB200 and GB300 as single chips, Rubin, RTX 3050 A Laptop, RTX 5070 SUPER, RTX PRO 6000D, Radeon Pro Vega 16 (Wikipedia's 307 GB/s looks wrong next to the Vega 20's 189), Instinct MI308X and MI350P, RX 7300, RX 7500.

**In the table, but one detail is uncertain:**

- Passive cooling was read on a source page for the V100, V100S, P100 PCIe, K80, T4, A10, A40, A100 PCIe, H100 PCIe, L4, L40S, RTX PRO 4500 Server, MI300X, MI25 and MI6. For the P4, P40, M40, A2, A30, L40, RTX PRO 6000 Server and the other Instinct cards it is general knowledge.
- The notes "needs an adapter board" and "needs a special board" are general knowledge too; the sources only say SXM or OAM module.
- V100 SXM3 and V100 DGXS use the general V100 line (900 GB/s). Their own speed was not confirmed.
- Memory size is empty for the RTX Spark and the laptop GTX 1050.
- BF16 hardware on Apple M1 to M4, and INT8, FP8 and FP4 hardware on M5 and M6: no clear statement found, so those formats are in neither column.
- "GB300-252" is taken to be the DGX Station because both have 252 GB of memory.
- NVIDIA "Embedded GPU" modules are treated as laptop chips.
- RTX 2000 Ada (224 GB/s) and the laptop RTX, RTX Ada and RTX PRO chips come from Wikipedia only. The RTX 2000E is assumed to match the RTX 2000, since Linux gives both one name.
