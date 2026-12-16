# Direct3D-V3 1.1 for ComfyUI: full quality, multiview and low VRAM

![Minotaur: Direct3D-V3 1.0 on the left, 1.1 on the right](docs/images/minotaur_10_vs_11.jpg)

**Direct3D-V3 1.1** refines a coarse 3D model against your picture, up to a 1536 grid. It is built into ComfyUI since version 0.49.0, it reads up to four views, and with MostAadTech's new node it runs with far less VRAM.

This page holds the four workflows from my video and one installer. Everything was measured on one PC: **RTX 5080 16 GB, 48 GB RAM, Windows 11, ComfyUI 0.49.0**, one seed per comparison. What was not tested is listed at the end; please read it.

## Which workflow?

| Workflow | What it does | Measured on my PC |
|---|---|---|
| **01 Full Quality** | ComfyUI's built-in Direct3D-V3 1.1 nodes, three stages (512, 1024, 1536). Coarse mesh from TRELLIS.2 or VecShape, by one switch. | Dwarf: about 8.5 minutes from picture to model, VRAM full at 15.2 GB |
| **02 Pixal3D MultiView** | One sheet with front, right, back and left. Pixal3D builds the base from four views and Direct3D-V3 reads the same four. Built-in nodes only. Stops at 1024. | Orc: 11.7 minutes, 14.6 GB VRAM, adds 20 to 28 GB of RAM |
| **03 Low VRAM** | MostAadTech's Direct3D-V3 1.1 node in its 6 GB mode at 1536. Coarse mesh from VecShape (default) or TRELLIS.2. **Start here on a small card.** | Dwarf: 4.2 minutes, about 6.1 GB of VRAM added |
| **04 Watertight + Texture** | The low-VRAM chain, then WTiVo closes the mesh and UltraTex paints it. | Dwarf: 11.1 minutes, about 8.2 GB of VRAM added, RAM peak 51 GB |

Workflows 01, 03 and 04 take **two pictures**: your color picture, and a grey clay version of it that Direct3D-V3 reads. No clay version? Load the color picture in both places. A workflow that makes the clay picture is on the [Direct3D-V3 1.0 page](https://github.com/pixelartistry/PixelArtistry-Direct3D-V3) (`PixelArtistry_Direct3D_07_Clay_Image`).

## What 1.1 changes

Same built-in nodes, same coarse mesh, same picture, same seed, 15 steps per stage. Only the model files differ.

| Model | Version | Sampling | Faces | Open edges |
|---|---|---|---|---|
| Dwarf | 1.0 / 1.1 | 171 / 196 s | 8.97 / 8.52 M | 209 / 760 |
| Minotaur | 1.0 / 1.1 | 386 / 447 s | 22.10 / 16.76 M | 5,563 / 1,830 |
| Paladin | 1.0 / 1.1 | 339 / 429 s | 15.55 / 16.07 M | 393 / 1,599 |

- **Clearer detail on two of three characters:** irises and eyelids on the dwarf, separated fur locks and a closed nose ring on the minotaur.
- **Not a clear win on the paladin,** where 1.0 is smoother and cleaner.
- **15 to 27 % slower,** at the same VRAM.
- **Very fine patterns can get lost.** 1.0 keeps the minotaur's chainmail everywhere, noisy and full of pinholes; 1.1 smooths most of it.

![Minotaur skirt: built-in 1.0, built-in 1.1, MostAadTech's node with fine detail guidance 5.5 and 1](docs/images/minotaur_chainmail.jpg)

## Four views

With only the front view, the back of a model is guessed. With four views it follows your sheet.

![Orc from behind: front view only on the left, four views on the right](docs/images/orc_front_only_vs_four_views.jpg)

- Orc to 1024: 453 s with the front view only, 645 s with four views.
- A heavy character costs much more: a monster with scales took 17 minutes to 1024 and 45 minutes to 1536. That is why workflow 02 stops at 1024.
- The workflow adds 20 to 28 GB of RAM. Close your browser first on a 48 GB PC.

## Low VRAM

![Dwarf: built-in nodes, MostAadTech's node in the 8 GB mode and in the 6 GB mode](docs/images/dwarf_mostaadtech_vs_builtin.jpg)

Workflow 03 exactly as it ships, on the dwarf: **250 s from picture to model, and about 6.1 GB of VRAM on top of what the desktop already used** (9.0 GB card peak with 2.9 GB idle). Step by step, each measured alone: VecShape about 5.5 GB, MostAadTech's node in the 6 GB mode about 4.1 GB.

That was measured on a 16 GB card. **It was not tested on a real 6 or 8 GB card.**

MostAadTech's node against the built-in nodes, same mesh and picture:

| Model | Built-in nodes, 15 steps | MostAadTech's node, 8 GB mode, 8 steps |
|---|---|---|
| Dwarf | 196 s sampling, 15.0 GB | 156 s whole job, 11.3 GB |
| Minotaur | 447 s sampling, 15.1 GB | 219 s whole job, 15.3 GB |
| Paladin | 429 s sampling, 15.1 GB | 175 s whole job, 15.1 GB |

- The step counts differ (his default 8 against 15), so this is not a like-for-like speed test.
- Detail is on par or better. His meshes have fewer than half the open edges and many more small loose pieces; watertight or remesh removes both.
- In the 6 GB mode a heavy character is shrunk to fit (`fit_large_meshes` on, as the workflow ships). With fit off the node stops on such a character.
- The 8 GB mode sets no limit on a bigger card.
- His node re-centres the model and scales it to 95 %. The built-in nodes keep its size.

## Watertight and textured

![Dwarf: before watertight, watertight at 1536, watertight at 1024](docs/images/dwarf_watertight.jpg)

- **WTiVo at 1536** closes the mesh (225 open edges before, 0 after) and keeps the detail. At 1024 it is twice as fast, but the eyes lose their irises.
- **UltraTex** paints 10 views from your color picture and bakes a 2048 color map.

![Dwarf textured with UltraTex](docs/images/dwarf_ultratex.jpg)

## Install (Windows)

1. [ComfyUI-Easy-Install](https://github.com/Tavris1/ComfyUI-Easy-Install) or another portable ComfyUI, **updated to 0.49.0 or newer**.
2. For workflows 03 and 04: **64-bit Python 3.12** on the PC ([python.org](https://www.python.org/downloads/windows/), keep "py launcher" ticked). MostAadTech's node builds its own Python environment with it, so ComfyUI's packages stay untouched.
3. On this page: **Code > Download ZIP**. Unzip it into `ComfyUI-Easy-Install\Add-Ons\`.
4. Close ComfyUI and double-click `Install-Direct3D-V3-1.1.bat`.

The installer asks about each part, so you only get what your workflow needs:

| Part | Needed by |
|---|---|
| Direct3D-V3 1.1 model files for the built-in nodes (Comfy-Org, no account needed) | 01, 02 |
| TRELLIS.2 and Pixal3D base models | 01 (TRELLIS.2), 02 (Pixal3D) |
| MostAadTech's Direct3D-V3 1.1 nodes and their models | 03, 04 |
| VecShape nodes and model | the coarse-mesh switch in 01, 03, 04 |
| WTiVo watertight nodes | 04 |
| UltraTex nodes, ComfyUI-GGUF and the texture models | 04 |

- It saves the package list of ComfyUI's Python before and after, installs only packages that are missing and never changes the version of one you already have.
- Files and node folders that are already there are kept. Safe to run twice.
- It copies the workflows into `ComfyUI\user\default\workflows\PixelArtistry_Direct3D11` and the sample pictures into `ComfyUI\input`.
- `Install-Direct3D-V3-1.1.bat DryRun` downloads nothing and only shows the plan.
- Models in another folder (`extra_model_paths.yaml`)? Run `set "D3D_MODELS=D:\your\models"` first, in the same console. Files already in either models folder are kept.

**Workflow 01 contains the VecShape nodes** for its switch. Without the VecShape pack ComfyUI reports them as missing when you open the file, even if you only use TRELLIS.2.

## What was tested, and what was not

Tested on the PC named above:

- All numbers and images on this page.
- All four workflow files load in ComfyUI 0.49.0 without missing nodes or errors.
- Workflow 03 exactly as it ships, end to end.
- Workflow 01 with the switch on VecShape, end to end. With TRELLIS.2 it ran before the switch was added.
- Workflow 02 end to end with the orc sheet.
- Workflow 04 end to end with VecShape, watertight and UltraTex, in a version that still had a second texture option. That option was removed afterwards; the UltraTex path is unchanged.

Not tested:

- **A real install with the installer.** Only its dry run was tested, on a PC where every part was already there: it found each part, kept everything, and all download links answered. No download, node pack install or model conversion has been run with this file. Its steps come from two earlier installers of mine that were tested on this PC.
- Any other GPU; real 6, 8 or 12 GB cards; a PC with 32 GB RAM or less; Windows 10; Linux.
- More than one seed per comparison.
- MostAadTech's node and the built-in nodes at the same step count.
- WTiVo on a card older than the RTX 50 series (its pack ships binaries for the RTX 50 series; see its README for older cards).

## Licences

- **This repository** (installer, workflows, images): MIT, see `LICENSE`.
- **Direct3D-V3 1.1** code and weights (DreamTech): MIT. Repacked model files by Comfy-Org; INT8 files by visualbruno.
- **MostAadTech's Direct3D-V3 1.1 nodes** and **VecShape nodes**: MIT. **VecShape** weights (DreamTech): MIT.
- **DINOv3 ViT-H+** image encoder (Meta): DINOv3 License.
- **TRELLIS.2** (Microsoft): MIT. **Pixal3D**, **BiRefNet**, **MoGe**: see their model pages.
- **UltraTex Modular nodes** (Mstafa-awad): GPL-3.0. **ComfyUI-GGUF** (city96): Apache-2.0. **WTiVo** (Mstafa-awad): GPL-3.0-or-later.
- **FLUX.2 klein base 9B** (Black Forest Labs; GGUF file by unsloth), used by UltraTex: **FLUX Non-Commercial License**. Read the licence yourself before you use the model or its results for paid work.
- **Qwen3-8B** (GGUF file by unsloth): Apache-2.0.

No model weights are in this repository. Every file is downloaded from its original publisher.

## Credits

Direct3D-V3 and VecShape by [DreamTech](https://github.com/DreamTechAI/Direct3D-V3). Built-in nodes and repacked models by [Comfy-Org](https://huggingface.co/Comfy-Org/Direct3D-v3). Direct3D-V3 1.1 nodes with the 6 GB and 8 GB modes, VecShape nodes, UltraTex Modular and WTiVo by [MostAadTech](https://github.com/Mstafa-awad/ComfyUI-Direct3D-V3-1.1-comfyui_nodes). INT8 conversion of 1.1 by [visualbruno](https://huggingface.co/visualbruno/Direct3D-V3-1.1-int8).
