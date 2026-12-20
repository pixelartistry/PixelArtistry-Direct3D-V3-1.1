# Direct3D-V3 1.1 for ComfyUI: full quality, multiview and low VRAM

![Minotaur: Direct3D-V3 1.0 on the left, 1.1 on the right](docs/images/minotaur_10_vs_11.jpg)

**Direct3D-V3 1.1** refines a coarse 3D model against your picture, up to a 1536 grid. It is built into ComfyUI since version 0.49.0, it reads up to four views, and with MostAadTech's new node it runs with far less VRAM.

This page holds the six workflows from my video and one installer. Every number was measured on one PC: **RTX 5080 16 GB, 48 GB RAM, Windows 11, ComfyUI 0.49.0**, one seed per comparison. The workflow table shows one final run of each file as it ships, on 16 December 2026. Other figures come from earlier setups, and I name the setup next to each. Each file was run once, on one character. What was not tested is listed at the end; please read it.

## Which workflow?

| Workflow | What it does | One final run of the file as it ships (RTX 5080 16 GB, 48 GB RAM) |
|---|---|---|
| **00 Grey Clay Image** (helper) | Turns your picture into the grey clay picture that Direct3D-V3 reads, with Qwen Image 2.1. Core nodes only. Run it first; see [Two pictures](#two-pictures). | 225 s on 17 December, same nodes and settings as the file on my 1.0 page. VRAM was not measured for this run. |
| **01 Full Quality** | ComfyUI's built-in Direct3D-V3 1.1 nodes, three stages (512, 1024, 1536). Coarse mesh from TRELLIS.2 (default) or VecShape, by one switch. Then WTiVo closes the mesh (on by default; one switch goes to Remesh). Also saves the raw mesh (every face) as a second GLB, and has an optional **Max detail** group with MostAadTech's node; see [Maximum detail](#maximum-detail-the-raw-mesh). | Dwarf, TRELLIS.2 coarse mesh, WTiVo on: **12.2 minutes**, about **13.1 GB VRAM added** (card peak 15.1 GB), RAM peak 38.7 GB. Mesh closed, 1 piece. |
| **02 Pixal3D MultiView** | One sheet with front, left, back and right, in that order. Pixal3D builds the base from four views (base at 1536), then MostAadTech's multiview node refines to 1536 against the same four views (8 GB mode, 160,000 tokens, fit on, 8 steps per stage). Then WTiVo (on by default) or Remesh. His node also has top and bottom inputs; they are not used here. | Orc sheet, WTiVo on: **13.5 minutes**, about **12.0 GB VRAM added** (card peak 14.6 GB), **RAM peak 51.3 GB**. Mesh: 15 open edges, 29 pieces. **RAM warning: above 48 GB, Windows swapped to disk. Close other programs; 64 GB is safer.** |
| **03 Low VRAM** | MostAadTech's node, 6 GB mode, 1536. Coarse mesh from VecShape (default) or TRELLIS.2, by one switch. Watertight (WTiVo) is **off by default** to save VRAM; Remesh cleans the mesh instead. Turn the switch **Watertight** on for one closed piece if you have about 8 GB free. Optional UltraTex texture, off by default. Also saves the raw mesh as a second, large GLB. **Start here on a small card.** | Dwarf, VecShape, 6 GB mode, texture off. As shipped (Watertight off): **4.4 minutes**, about **5.3 GB VRAM added** (card peak 7.0 GB), RAM peak 33.4 GB. Mesh: 0 open edges, 19 pieces (one main piece with 99.98 % of the faces, 18 tiny ones). With Watertight on: **6.4 minutes**, about **8.1 GB added** (card peak 10.9 GB), RAM peak 43.6 GB, 0 open edges, 1 piece. |
| **04 Watertight + Texture** | MostAadTech's node with `gpu_memory` on auto. Coarse mesh from VecShape (default) or TRELLIS.2, WTiVo on by default, UltraTex always. | Dwarf, VecShape, WTiVo, UltraTex: **11.2 minutes**, about **8.4 GB VRAM added** (card peak 10.0 GB), **RAM peak 51.3 GB**. Mesh: 7 open edges, 2 pieces. **RAM warning: above 48 GB, Windows swapped to disk. Close other programs; 64 GB is safer.** |
| **05 Native Single or MultiView** (optional) | Built-in nodes only, no custom node pack, no watertight (Remesh). Switch *Views*: a single picture with TRELLIS.2 (default) or a four-view sheet with Pixal3D. Switch *Final detail*: 1536 (default) or 1024. | Single view to 1536 (dwarf): **11.3 minutes**, about **13.8 GB VRAM added**, RAM peak 25.1 GB, mesh closed, 17 pieces. Four views to 1024 (orc): **11.4 minutes**, about **13.3 GB VRAM added**, RAM peak 39.5 GB, mesh closed, 376 pieces. Four views to 1536 was not run with this file. |

**Practically closed, not guaranteed watertight.** WTiVo closes the mesh, then the cut down to 2 million faces can open a few edges again: 7 open edges in 04 and 15 in 02 here. 01 ended with none, and so did 03 with Watertight on. Open edges are not the whole story either: 02 and 05 (orc) also leave many small loose pieces.

<a id="two-pictures"></a>Workflows 01, 03 and 04, and 05 with a single picture, take **two pictures**: your color picture, and a grey clay version of it that Direct3D-V3 reads. No clay version? Load the color picture in both places. Workflow **00 Grey Clay Image** in this repository makes the clay picture: upload your color picture, run it, then load the saved clay image (in `output\clay`) into the second Load Image, *Reference for Direct3D-V3 (clay or normal map)*. It needs the three Qwen Image 2.1 files listed under [Install](#install-windows). Workflows 02 and 05 (four views) take one sheet instead: front, left, back and right in a row, as in the sample `PA_orc_sheet.png`.

## Install (Windows)

1. [ComfyUI-Easy-Install](https://github.com/Tavris1/ComfyUI-Easy-Install) or another portable ComfyUI, **updated to 0.49.0 or newer**.
2. For workflows 02, 03 and 04: **64-bit Python 3.12** on the PC ([python.org](https://www.python.org/downloads/windows/), keep "py launcher" ticked). MostAadTech's node builds its own Python environment with it, so ComfyUI's packages stay untouched.
3. On this page: **Code > Download ZIP**. Unzip it into `ComfyUI-Easy-Install\Add-Ons\`.
4. Close ComfyUI and double-click `Install-Direct3D-V3-1.1.bat`.

The installer asks about each part, so you only get what your workflow needs:

| Part | Needed by |
|---|---|
| Direct3D-V3 1.1 model files for the built-in nodes (Comfy-Org, no account needed) | 01, 05 |
| TRELLIS.2 model | 01, 03, 04, 05 |
| Pixal3D multiview model | 02, 05 |
| MostAadTech's Direct3D-V3 1.1 nodes and their models, and 64-bit Python 3.12 | 02, 03, 04 |
| VecShape nodes and model | 01, 03, 04 |
| WTiVo watertight nodes | 01, 02, 03, 04 |
| UltraTex nodes, ComfyUI-GGUF and the texture models | 04, and 03 for its texture switch |

- It saves the package list of ComfyUI's Python before and after, installs only packages that are missing and never changes the version of one you already have.
- Files and node folders that are already there are kept. Safe to run twice.
- It does **not** download the models of workflow 00. Get the three Qwen Image 2.1 files from [Comfy-Org/Qwen-Image-2.1](https://huggingface.co/Comfy-Org/Qwen-Image-2.1) (about 7 GB for the first, 9 GB for the second) into ComfyUI's model folders: `diffusion_models\qwen_image_2.1_int8_convrot.safetensors`, `text_encoders\qwen3vl_8b_int8_convrot.safetensors`, `vae\qwen_image_2.1_vae_bf16.safetensors`. If one is missing, ComfyUI lists it when you load the workflow.
- It copies the workflows into `ComfyUI\user\default\workflows\PixelArtistry_Direct3D11` and the sample pictures into `ComfyUI\input`.
- `Install-Direct3D-V3-1.1.bat DryRun` downloads nothing and only shows the plan.
- Models in another folder (`extra_model_paths.yaml`)? Run `set "D3D_MODELS=D:\your\models"` first, in the same console. Files already in either models folder are kept.

**Install every part a file contains.** ComfyUI checks the whole file before it starts, also the side a switch does not use. This comes from reading ComfyUI's code (`execution.py`), not from a test of mine. So:

- A missing node pack stops the whole run, also when the switch leaves it out. Workflow 01 needs the VecShape pack even on TRELLIS.2, and workflow 03 needs the UltraTex and ComfyUI-GGUF packs even with *Texture* off.
- The model files of both sides of the coarse-mesh switch (and of *Views* in 05) must be in place.
- In workflow 03 with *Texture* off and only the texture model files missing, ComfyUI reports errors for the texture outputs and still runs the rest.
- Workflow 05 needs no custom node pack, but all three sample pictures (`PA_monster.png`, `PA_monster_clay.png`, `PA_orc_sheet.png`) must be in `ComfyUI\input`, for both of its branches.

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

These figures are from the built-in four-view chain (Pixal3D base, built-in Direct3D-V3 nodes to 1024), which is now in workflow 05, not 02:

- Orc to 1024: 453 s with the front view only, 645 s with four views (Pixal3D base 1024). The former workflow 02 (orc, to 1024, Pixal3D base 1536) took 700 s at 14.6 GB.
- A heavy character costs much more: a monster with scales, four views, took 17 minutes to 1024 and 45 minutes to 1536. For four views in workflow 05, switch *Final detail* off (1024).
- That chain adds 20 to 28 GB of RAM. Close your browser first on a 48 GB PC.

Workflow 02 now refines with MostAadTech's multiview node. One test, orc, to 1536 (8 GB mode, fit off, Pixal3D base 1024, no watertight, no remesh): 594 s. It was crisper than the built-in nodes at 1024, but the back followed the sheet less closely. In his 6 GB mode (574 s, fit on, 80,000 tokens) the card peaked at 13.3 GB and the 48 GB PC ran out of RAM (50.7 GB reported). The final run of workflow 02 is in the table at the top: 809 s with WTiVo on, fit on and a Pixal3D base at 1536.

## Low VRAM

![Dwarf: built-in nodes, MostAadTech's node in the 8 GB mode and in the 6 GB mode](docs/images/dwarf_mostaadtech_vs_builtin.jpg)

Workflow 03 as it ships (Watertight off, VecShape, texture off), on the dwarf: **261 s (4.4 minutes) from picture to model, and about 5.3 GB of VRAM on top of what the desktop already used** (card peak 7.0 GB with 1.7 GB idle, RAM peak 33.4 GB). The final 2-million-face mesh had 0 open edges and 19 pieces: one main piece with 99.98 % of the faces and 18 tiny ones. With the switch **Watertight** on, the same file took **381 s (6.4 minutes) and added about 8.1 GB** (card peak 10.9 GB, RAM peak 43.6 GB) and gave one closed piece. The extra 2.8 GB comes mostly from the short step that cuts the watertight mesh down to 2 million faces. The WTiVo pack must be installed even with Watertight off, because ComfyUI checks the whole file before it starts.

That was measured on a 16 GB card. **It was not tested on a real 6 or 8 GB card.**

MostAadTech's node against the built-in nodes, same mesh and picture:

| Model | Built-in nodes, 15 steps | MostAadTech's node, 8 GB mode, 8 steps |
|---|---|---|
| Dwarf | 196 s sampling, 15.0 GB | 156 s whole job, 11.3 GB |
| Minotaur | 447 s sampling, 15.1 GB | 219 s whole job, 15.3 GB |
| Paladin | 429 s sampling, 15.1 GB | 175 s whole job, 15.1 GB |

- The step counts differ (his default 8 against 15), so this is not a like-for-like speed test.
- Detail is on par or better. His meshes have fewer than half the open edges and many more small loose pieces; watertight or remesh removes both.
- In the 6 GB mode a heavy character is shrunk to fit (`fit_large_meshes` on, as workflow 03 is set). With fit off the node stops on such a character.
- The 8 GB mode sets no limit on a bigger card.
- His node re-centres the model and scales it to 95 %. The built-in nodes keep its size.

## Maximum detail: the raw mesh

![Mech: workflow 04 result on the left, the raw mesh at 20 steps on the right](docs/images/mech_raw_vs_processed.jpg)

The most detail is in the **raw mesh**, straight out of Direct3D-V3. Watertight, the cut to 2 million faces and the texture step each remove some of it. Workflow 01 now saves the raw mesh as a second GLB by default (`Save GLB (raw mesh, every face)`), and has a muted group **Max detail** with MostAadTech's node at 1536 and 20 steps. To use it: select the group, press Ctrl+M to unmute it, and set **Refiner** to true. Left unmuted, his node runs anyway and adds its full time, so mute it again when you switch back.

The figures below come from jobs with only VecShape, MostAadTech's node and a save of the raw mesh, not from workflow 01 itself. Mech, VecShape coarse mesh, 1536, `gpu_memory` auto:

| Steps | Time | VRAM added | RAM peak | Faces | Open edges | Loose pieces |
|---|---|---|---|---|---|---|
| 8 | 271 s | about 11.8 GB | 34.4 GB | 16.1 M | 823 | 1,840 |
| 20 | 381 s | about 12.9 GB | 34.2 GB | 16.8 M | 2,920 | 32 |

- 20 steps gave crisper edges and far fewer loose pieces, for about 2 minutes and 1 GB more.
- The raw mesh is large: 16 to 29 million faces, 290 to 520 MB per file. It is not closed; use it for close-ups, sculpting or baking.

**Tokens decide the VRAM, not the model.** MostAadTech's node turns the model into tokens at 1536. Its setting `gpu_memory` (auto, 8 GB or 6 GB) caps them; on my 16 GB card *auto* allowed up to 200,000. A dwarf needed 72,000 tokens, the minotaur and the mech about 133,000, and a realistic bust about 209,000. Above about 150,000 my 16 GB card overfilled: each step took 120 to 160 s instead of 12 to 16 s, and the run did not finish within an hour. With `max_tokens` set to 150,000 the node shrinks the model a little to fit (here to 89 % of its size), and the bust finished in 10.6 minutes with the card at 15.4 GB. On a 16 GB card, set `max_tokens` to 150,000 for heavy models.

### Realistic faces: the coarse mesh matters

![Bust: raw mesh on a VecShape coarse mesh on the left, on a Pixal3D coarse mesh on the right](docs/images/pilot_vecshape_vs_pixal3d.jpg)

Direct3D-V3 adds detail to the shape it gets; it does not fix the shape. On a realistic bust the VecShape coarse mesh already had a too-wide face with squinting eyes, and the refined mesh kept it. The Pixal3D coarse mesh (its single-picture model, not the multiview model of workflows 02 and 05; here with a horizontal field of view of 25° instead of the 42.6° MoGe estimated) gave open eyes with irises, natural proportions and fuller lips, and Direct3D-V3 kept them: 8.8 minutes, card peak 15.1 GB, RAM peak 39.6 GB, 28.8 M faces. It is still older and harsher than the picture, and the cut-off chest stays open at the bottom.

- **VecShape** stayed the better base for the hard-surface mech and the stylised dwarf; **Pixal3D** was better on the realistic face. One test each.
- Coarse meshes alone, same bust: VecShape 57 s, Pixal3D 168 s, TRELLIS.2 138 s. TRELLIS.2 was sharper than VecShape but stern and older.
- A field of view of 25° made the face a little wider and flatter, closer to the photo; it did not close the bottom.
- None of the workflows uses a single-view Pixal3D base with MostAadTech's node yet.

## Watertight and textured

![Dwarf: before watertight, watertight at 1536, watertight at 1024](docs/images/dwarf_watertight.jpg)

- **Watertight is a post step in workflows 01 to 04.** WTiVo is on by default in 01, 02 and 04; one switch goes to the faster Remesh. In 03 it is off by default (it saves about 2.8 GB of VRAM and 2 minutes); switch **Watertight** on there for one closed piece. Workflow 05 has Remesh only.
- **WTiVo at 1536** closes the mesh (225 open edges before, 0 after) and keeps the detail. On its own it took 134 to 162 s on the dwarf, so about 2 minutes more. At 1024 it is twice as fast, but the eyes lose their irises.
- **UltraTex** paints 10 views from your color picture and bakes a 2048 color map. Workflow 04 always does it; workflow 03 only with its *Texture* switch on (off by default). In the final run on the dwarf it left a small white, unpainted patch on the neck behind the ear, and the eyes are slightly blurry up close.

![Dwarf textured with UltraTex](docs/images/dwarf_ultratex.jpg)

## What was tested, and what was not

Tested on the PC named above:

- All numbers and images on this page, each with the setup named next to it. The five files were each run once in their final form.
- All five workflow files load in ComfyUI 0.49.0 without missing nodes. Workflow 00 was not loaded from this repository: it is the file from my 1.0 page (run on 17 December, 225 s) with a new note.
- The installer's dry run.

Not tested:

- **Pressing Run in the editor on the five files.** Each file was run once as it ships, as a job built from the file, with only the input pictures changed. More than one run per file and more than one character per file were not tested.
- **Four views to 1536 in workflow 05.**
- **A real install with the installer.** Only its dry run was tested, on a PC where every part was already there: it found each part, kept everything, and all download links answered. No download, node pack install or model conversion has been run with this file. Its steps come from two earlier installers of mine that were tested on this PC.
- How ComfyUI treats missing node packs and models behind a switch: that comes from reading its code.
- Any other GPU; real 6, 8 or 12 GB cards; a PC with 32 GB RAM or less; Windows 10; Linux.
- More than one seed per comparison.
- MostAadTech's node and the built-in nodes at the same step count.
- The **Max detail** group in workflow 01 run from the file itself: its figures come from jobs with the same node and settings.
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
- **Qwen Image 2.1**, its **Qwen3-VL 8B** text encoder and its VAE, used by workflow 00 (Qwen, repacked by Comfy-Org): the Comfy-Org repository is tagged **Qwen Research License**. That licence allows research or evaluation only; commercial use needs a separate licence from Qwen. Read it yourself before you use the model or its results for paid work. The original Qwen3-VL-8B model is Apache-2.0, but the repacked INT8 file sits in the Qwen Image 2.1 repository under the Qwen Research License.

No model weights are in this repository. Every file is downloaded from its original publisher.

## Credits

Direct3D-V3 and VecShape by [DreamTech](https://github.com/DreamTechAI/Direct3D-V3). Built-in nodes and repacked models by [Comfy-Org](https://huggingface.co/Comfy-Org/Direct3D-v3). Direct3D-V3 1.1 nodes with the 6 GB and 8 GB modes, VecShape nodes, UltraTex Modular and WTiVo by [MostAadTech](https://github.com/Mstafa-awad/ComfyUI-Direct3D-V3-1.1-comfyui_nodes). INT8 conversion of 1.1 by [visualbruno](https://huggingface.co/visualbruno/Direct3D-V3-1.1-int8).
