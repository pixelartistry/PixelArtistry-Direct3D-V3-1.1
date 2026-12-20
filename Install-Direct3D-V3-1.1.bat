@echo off
setlocal EnableDelayedExpansion
title PixelArtistry - Direct3D-V3 1.1 Installer
chcp 65001 >nul

rem ==========================================================================
rem  Direct3D-V3 1.1 for ComfyUI (Windows, Easy-Install / portable) - installer
rem  by PixelArtistry
rem
rem  Direct3D-V3 1.1 runs on nodes that are part of ComfyUI since 0.49.0.
rem  Without any of the optional parts this script installs NO Python packages
rem  and NO custom nodes. It
rem    1. checks that your ComfyUI is 0.49.0 or newer,
rem    2. downloads the model files for the built-in nodes from Comfy-Org on
rem       Hugging Face (not gated, no account needed) into ComfyUI\models,
rem    3. installs the optional parts you say Y to (see below),
rem    4. copies the six PixelArtistry workflows and the sample images.
rem
rem  Optional parts, each asked separately and each only if it is not there yet:
rem    A. MostAadTech's Direct3D-V3 1.1 nodes (workflows 02, 03 and 04)
rem       Mstafa-awad/ComfyUI-Direct3D-V3-1.1-comfyui_nodes (MIT), pinned commit.
rem       His own setup builds a PRIVATE Python runtime inside the node folder
rem       (.runtime, about 7.7 GB) and downloads the INT8 stage models
rem       (visualbruno/Direct3D-V3-1.1-int8, MIT, 5.1 GB) and the image encoder
rem       DINOv3 ViT-H+ (Meta, DINOv3 License, GATED on Hugging Face, 3.4 GB).
rem       Needs 64-bit Python 3.12 installed on the PC (python.org, "py" launcher).
rem    B. VecShape nodes and model (coarse-mesh switch in workflows 01, 03, 04)
rem       Mstafa-awad/VecShape-ComfyUI-nodes (MIT), pinned commit. The model
rem       (wushuang98/VecShape, MIT) is downloaded once (17.4 GB) and converted
rem       to the 4.7 GB INT8 folder models\VecShape_int8 with the nodes' own
rem       tools\quantize_vecshape.py; the 17.4 GB are deleted afterwards.
rem    C. WTiVo watertight nodes (workflows 01, 02, 03 and 04)
rem       Mstafa-awad/WTiVo-WatertightVoxel-ComfyuiNode (GPL-3.0-or-later), pinned commit.
rem    D. UltraTex texture nodes and models (workflows 03 and 04; workflow 03
rem       loads the nodes although its texture switch is off by default)
rem       Mstafa-awad/UltraTex-ComfyUI-nodes ("UltraTex Modular", GPL-3.0) and
rem       city96/ComfyUI-GGUF (Apache-2.0), pinned commits. Models: UltraTex LoRA
rem       and decoder (Yibo-Zhang/UltraTex on ModelScope), FLUX.2 VAE
rem       (Comfy-Org/flux2-klein-9B), FLUX.2 klein base 9B Q4_0 GGUF (unsloth;
rem       FLUX Non-Commercial License), Qwen3-8B Q6_K GGUF (unsloth, Apache-2.0).
rem
rem  Models for the built-in nodes: Direct3D-V3 1.1 by DreamTech (MIT), repacked
rem  by Comfy-Org. Its image encoder is Meta's DINOv3 ViT-H+ (DINOv3 License).
rem  TRELLIS.2 (MIT) and Pixal3D as base models, BiRefNet, MoGe.
rem  Which workflow uses which of these: the Direct3D-V3 1.1 files of the built-in
rem  nodes 01 and 05, the TRELLIS.2 model 01, 03, 04 and 05, the Pixal3D model
rem  02 and 05. Workflow 05 uses built-in nodes only (no optional part).
rem
rem  Workflow 00 (Grey Clay Image) uses Qwen Image 2.1 files (Qwen Research License;
rem  qwen_image_2.1_int8_convrot, qwen3vl_8b_int8_convrot, qwen_image_2.1_vae_bf16 from
rem  Comfy-Org/Qwen-Image-2.1). This script does not download them: if one is missing,
rem  ComfyUI lists it when you load the workflow.
rem
rem  Safety rules for the optional parts: part A runs in its own runtime and
rem  adds nothing to ComfyUI's Python except "trimesh" if it is missing. For
rem  parts B, C and D this installer adds only packages that are missing
rem  (trimesh, moderngl, glcontext, scipy, einops, psutil, threadpoolctl, gguf,
rem  transformers, huggingface_hub, scikit-image) after a pip dry run, and never
rem  changes a version that is already installed. It never installs or changes
rem  Triton in ComfyUI's Python; it only tells you if Triton is missing. It saves
rem  the package list before and after and shows what was added. An existing
rem  node folder is never overwritten.
rem
rem  Run it from one of these places:
rem    - ComfyUI-Easy-Install\Add-Ons\<any folder>\
rem    - ComfyUI-Easy-Install\Add-Ons\
rem    - the folder that contains "python_embeded" and "ComfyUI"
rem  Close ComfyUI first if you install an optional part. Safe to run twice:
rem  what is already there is kept, a broken download of a built-in model
rem  continues where it stopped.
rem
rem  Options (any order):
rem    NoPause   no questions (downloads the Direct3D-V3 files for the built-in
rem              nodes only, no optional part), no pause
rem    All       no questions, download and install everything; needs a Hugging
rem              Face token in HF_TOKEN or a saved login for the gated DINOv3
rem    DryRun    download and install nothing, only check the links and show the plan
rem  Models in another folder (extra_model_paths.yaml)? Set D3D_MODELS first:
rem    set "D3D_MODELS=D:\ComfyModels\models"
rem  New built-in model files go into D3D_MODELS. New models of the optional
rem  parts always go where their nodes look: ComfyUI\models and the node folder
rem  of part A. A file that is already in either models folder is kept.
rem
rem  TESTED (16 December 2026, Windows 11, RTX 5080 16 GB, embedded Python
rem  3.12.10, PyTorch 2.8.0+cu128): only "All DryRun" on a PC where every part
rem  was already installed. It found each part, kept everything and all links
rem  answered. NOT TESTED: a real install with this file. No download, no node
rem  pack install and no model conversion has been run with it; those steps
rem  come from two earlier installers of mine that were tested on the same PC.
rem  Also not tested: other GPUs, a PC without Python 3.12, a first-time
rem  Hugging Face login, Windows 10, WTiVo on cards older than the RTX 50 series.
rem  See README.md next to this file for what exactly was tested.
rem ==========================================================================

set "HF=https://huggingface.co/Comfy-Org"
set "MIN_MINOR=49"
set "WF_REPO=https://github.com/pixelartistry/PixelArtistry-Direct3D-V3-1.1"
set "WF_URL=https://raw.githubusercontent.com/pixelartistry/PixelArtistry-Direct3D-V3-1.1/main/workflows"
set "D3_NAME=ComfyUI-Direct3D-V3-1.1-comfyui_nodes"
set "D3_COMMIT=a39a64491a247454421292f9f4e64effd76c4de8"
set "D3_URL=https://github.com/Mstafa-awad/ComfyUI-Direct3D-V3-1.1-comfyui_nodes/archive/%D3_COMMIT%.zip"
set "DINO_PAGE=https://huggingface.co/facebook/dinov3-vith16plus-pretrain-lvd1689m"
set "UT_NAME=comfyui_ultratex_modular"
set "UT_COMMIT=8b3715605fa5f08d4de7f858d3ba8c16f94e7b0c"
set "UT_URL=https://github.com/Mstafa-awad/UltraTex-ComfyUI-nodes/archive/%UT_COMMIT%.zip"
set "GG_NAME=ComfyUI-GGUF"
set "GG_COMMIT=4dfc025e4be06ba9c210bd1189546f7af67f445d"
set "GG_URL=https://github.com/city96/ComfyUI-GGUF/archive/%GG_COMMIT%.zip"
set "WT_NAME=WTiVo-WatertightVoxel-ComfyuiNode"
set "WT_COMMIT=fb9e9ea6a7deec965d3a4bf43ba7a4a9ff3856f3"
set "WT_URL=https://github.com/Mstafa-awad/WTiVo-WatertightVoxel-ComfyuiNode/archive/%WT_COMMIT%.zip"
set "VS_NAME=VecShape-ComfyUI-nodes"
set "VS_COMMIT=3afe2c5b9dfb72bb77a5b35ee727d23457c8b9a8"
set "VS_URL=https://github.com/Mstafa-awad/VecShape-ComfyUI-nodes/archive/%VS_COMMIT%.zip"
set "VS_HF=https://huggingface.co/wushuang98/VecShape/resolve/91ce3b055dd3564e5db9f519e5a63195ce640050"
set "VS_DIT_SHA=771b2267d7612ab94a4ef5add30ba6108c649334312f2f563e5735a000bcc7f6"
set "VS_VAE_SHA=4d80fd3c9aeaa65641b2de51aaea55e986a85ed584a43d9f03527cb649df17dd"
set "KLEIN_PAGE=https://huggingface.co/black-forest-labs/FLUX.2-klein-base-9B"
set "KLEIN_FILE=flux-2-klein-base-9b-Q4_0.gguf"
set "KLEIN_URL=https://huggingface.co/unsloth/FLUX.2-klein-base-9B-GGUF/resolve/62ede6c5d20015b63112603ae59b556ca75f5bc9/flux-2-klein-base-9b-Q4_0.gguf"
set "KLEIN_SHA=02d4c2b55b5a6d4aca65eafd0f0eabe8c1e3837391042b6879be04eb99c7e116"
set "QWEN_FILE=Qwen3-8B-Q6_K.gguf"
set "QWEN_URL=https://huggingface.co/unsloth/Qwen3-8B-GGUF/resolve/a6adef130ffb23ddaf1a62fec9dced968c9bc482/Qwen3-8B-Q6_K.gguf"
set "QWEN_SHA=0eaec718fdeab0f429dfa0ec481c090388811f5e63785ddb582292f4ef3c3827"
set "COMFYORG=https://huggingface.co/Comfy-Org/flux2-klein-9B/resolve/1138ce884c8e977cdacacbe779784fec4426bb3f/split_files"
set "UTX=https://www.modelscope.ai/models/Yibo-Zhang/UltraTex/resolve/master"
set "LORA_SHA=3b1915177a81bc2ab43f501355bf39113df0128e6cbc6fedf8b8621d5e06a01c"
set "DEC_SHA=981dc4c52481687c6da4e6211617615a2b2bcc33456e1953ee6c5478aa00025b"

set "NOPAUSE="
set "ALL="
set "DRY="
set "FAILED="
for %%A in (%*) do (
    if /i "%%~A"=="NoPause" set "NOPAUSE=1"
    if /i "%%~A"=="All" set "ALL=1" & set "NOPAUSE=1"
    if /i "%%~A"=="DryRun" set "DRY=1"
)

echo.
echo  ============================================================
echo    Direct3D-V3 1.1 for ComfyUI - installer by PixelArtistry
echo    Model by DreamTech, nodes built into ComfyUI 0.49.0+
echo    Optional node packs by MostAadTech and city96
echo  ============================================================
echo.

rem ---------------------------------------------------------------- 1. find ComfyUI
set "ROOT="
if exist "%~dp0python_embeded\python.exe" if exist "%~dp0ComfyUI\main.py" set "ROOT=%~dp0."
if not defined ROOT if exist "%~dp0..\python_embeded\python.exe" if exist "%~dp0..\ComfyUI\main.py" set "ROOT=%~dp0.."
if not defined ROOT if exist "%~dp0..\..\python_embeded\python.exe" if exist "%~dp0..\..\ComfyUI\main.py" set "ROOT=%~dp0..\.."
if not defined ROOT (
    echo  [STOP] ComfyUI not found. Put this file into ComfyUI-Easy-Install\Add-Ons\
    echo         or next to the folders "python_embeded" and "ComfyUI".
    goto :fail
)
for %%I in ("%ROOT%") do set "ROOT=%%~fI"
set "COMFY=%ROOT%\ComfyUI"
echo  ComfyUI folder: %COMFY%

rem ---------------------------------------------------------------- 2. version
set "VER="
if exist "%COMFY%\comfyui_version.py" (
    for /f "tokens=2 delims==" %%V in ('findstr /b "__version__" "%COMFY%\comfyui_version.py"') do set "VER=%%~V"
)
if defined VER set "VER=%VER: =%"
if defined VER set "VER=%VER:"=%"
if not defined VER (
    echo  [WARN] Could not read the ComfyUI version. Direct3D-V3 1.1 needs 0.49.0 or newer.
    goto :version_done
)
for /f "tokens=1,2 delims=." %%a in ("%VER%") do set "VMAJ=%%a" & set "VMIN=%%b"
set "OLD="
if %VMAJ% EQU 0 if %VMIN% LSS %MIN_MINOR% set "OLD=1"
if defined OLD (
    echo  [STOP] ComfyUI %VER% is too old. Direct3D-V3 1.1 needs ComfyUI 0.49.0 or newer.
    echo         Update first: Easy-Install has "Update Comfy and Nodes" in its Update folder,
    echo         or use ComfyUI Manager, Update ComfyUI. Then run this file again.
    if not defined DRY goto :fail
) else (
    echo  ComfyUI version: %VER%  [ok]
)
:version_done

rem ---------------------------------------------------------------- 3. where the models go
if defined D3D_MODELS (set "MODELS=%D3D_MODELS%") else (set "MODELS=%COMFY%\models")
if not exist "%MODELS%" (
    echo  [STOP] Models folder not found: %MODELS%
    goto :fail
)
echo  Models folder:  %MODELS%
echo.

rem ---------------------------------------------------------------- 4. what to download and install
set "GET_INT8=" & set "GET_T2=" & set "GET_PIX="
set "OPT_D3=" & set "OPT_VS=" & set "OPT_WT=" & set "OPT_UT="
if defined ALL set "GET_INT8=1" & set "GET_T2=1" & set "GET_PIX=1"
if defined ALL set "OPT_D3=1" & set "OPT_VS=1" & set "OPT_WT=1" & set "OPT_UT=1"
if defined NOPAUSE goto :plan_done
echo  Always downloaded: Direct3D-V3 1.1 for workflows 01 and 05 (three stage models
echo  2.8 GB each, image encoder 1.6 GB) and the background remover (0.4 GB). About 10.5 GB.
echo.
choice /c YN /n /m "  INT8 models for the built-in nodes, 512 and 1024 (2.9 GB)? No workflow loads them. [Y/N] "
if not errorlevel 2 set "GET_INT8=1"
choice /c YN /n /m "  TRELLIS.2 model, VAE, encoder, MoGe (7.7 GB; workflows 01, 03, 04, 05)? Skip if you have the pack. [Y/N] "
if not errorlevel 2 set "GET_T2=1"
choice /c YN /n /m "  Pixal3D Multi-View model (5.2 GB; workflows 02, 05; also needs TRELLIS.2 VAE, encoder)? [Y/N] "
if not errorlevel 2 set "GET_PIX=1"
echo.
echo  Optional parts with custom nodes. Close ComfyUI before you say Y to one of them.
echo  Node folders and models that are already there are kept.
echo.
echo  A. Needs 64-bit Python 3.12 on this PC and access to the gated DINOv3 model on
echo     Hugging Face. Builds a private runtime (7.7 GB), models 5.1 GB + 3.4 GB.
choice /c YN /n /m "  MostAadTech's Direct3D-V3 1.1 nodes (workflows 02, 03 and 04)? [Y/N] "
if not errorlevel 2 set "OPT_D3=1"
echo  B. Downloads 17.4 GB once and turns it into a 4.7 GB model. Needs about 23 GB
echo     of free space while it does that.
choice /c YN /n /m "  VecShape nodes and model (coarse-mesh switch in workflows 01, 03, 04)? [Y/N] "
if not errorlevel 2 set "OPT_VS=1"
choice /c YN /n /m "  WTiVo watertight nodes (workflows 01 to 04)? [Y/N] "
if not errorlevel 2 set "OPT_WT=1"
echo  D. Models about 12.4 GB. FLUX.2 klein is under the FLUX Non-Commercial License.
echo     Workflow 03 loads these nodes too ^(its texture switch is off by default^), so it needs them.
choice /c YN /n /m "  UltraTex texture nodes and models (workflows 03 and 04)? [Y/N] "
if not errorlevel 2 set "OPT_UT=1"
echo.
:plan_done

set "PY=%ROOT%\python_embeded\python.exe"
set "CN=%COMFY%\custom_nodes"
set "CMODELS=%COMFY%\models"
set "D3_DIR=%CN%\%D3_NAME%"
set "D3_WORKER=%D3_DIR%\.runtime\Scripts\python.exe"
set "UT_DIR=%CN%\%UT_NAME%"
set "GG_DIR=%CN%\%GG_NAME%"
set "WT_DIR=%CN%\%WT_NAME%"
set "VS_DIR=%CN%\%VS_NAME%"
set "SNAP_BEFORE=%ROOT%\direct3d-v3-1.1_pip_before.txt"
set "SNAP_AFTER=%ROOT%\direct3d-v3-1.1_pip_after.txt"
set "UNZ=%COMFY%\_pixelartistry_install_tmp"
set "T=%TEMP%\d3dv3_11_install"
set "ANYCN="
if defined OPT_D3 set "ANYCN=1"
if defined OPT_VS set "ANYCN=1"
if defined OPT_WT set "ANYCN=1"
if defined OPT_UT set "ANYCN=1"
if not defined ANYCN goto :checks_done

rem ---------------------------------------------------------------- 5. checks for the optional parts
echo  Checking this PC for the optional parts...
if not exist "%T%" mkdir "%T%"
if not exist "%CN%" (
    echo  [STOP] Folder not found: %CN%
    if not defined DRY goto :fail
)
set "PYOK=1"
"%PY%" -I -c "import sys" >nul 2>&1
if not "%errorlevel%"=="0" set "PYOK="
if not defined PYOK (
    echo  [STOP] ComfyUI's Python does not start: %PY%
    if not defined DRY goto :fail
)

rem ComfyUI must be closed. Port: the --port value in "Start ComfyUI.bat", else 8188.
set "PORT="
if exist "%T%\port.txt" del "%T%\port.txt"
if defined PYOK if exist "%ROOT%\Start ComfyUI.bat" "%PY%" -I -c "import sys,re;t=open(sys.argv[1],errors='ignore').read();m=[x for l in t.splitlines() if not re.match(r'\s*(rem\b|::)',l,re.I) for x in re.findall(r'--port[= ]+(\d+)',l)];print(m[-1] if m else '')" "%ROOT%\Start ComfyUI.bat" > "%T%\port.txt" 2>nul
if exist "%T%\port.txt" set /p PORT=<"%T%\port.txt"
if not defined PORT set "PORT=8188"
netstat -ano | findstr /r /c:":%PORT% .*LISTENING" >nul 2>&1
if not errorlevel 1 (
    echo  [STOP] ComfyUI seems to be running on port %PORT%. Close it first, then run this file again.
    if not defined DRY goto :fail
)

where nvidia-smi >nul 2>&1
if errorlevel 1 (
    echo  [STOP] No NVIDIA driver found ^(nvidia-smi is missing^). The optional parts need an NVIDIA RTX card.
    if not defined DRY goto :fail
    goto :gpu_done
)
for /f "usebackq delims=" %%G in (`nvidia-smi --query-gpu^=name^,memory.total --format^=csv^,noheader`) do echo  GPU: %%G
:gpu_done

if not defined OPT_D3 goto :syspy_done
rem Ask Python 3.12 for its own python.exe path and use that file, not the launcher. Do not trust
rem errorlevel here: the new "Python install manager" py.exe exits with negative codes such as
rem 0xA0000006 when 3.12 is missing, and "if errorlevel 1" counts a negative code as success.
set "SYSPY="
if exist "%T%\syspy.txt" del "%T%\syspy.txt"
py -3.12 -c "import sys,sysconfig;print(sys.executable if sys.version_info[:2]==(3,12) and sysconfig.get_platform()=='win-amd64' else '')" > "%T%\syspy.txt" 2>nul
if exist "%T%\syspy.txt" set /p SYSPY=<"%T%\syspy.txt"
if defined SYSPY if not exist "%SYSPY%" set "SYSPY="
if defined SYSPY goto :syspy_found
if exist "%T%\syspy.txt" del "%T%\syspy.txt"
python -c "import sys,sysconfig;print(sys.executable if sys.version_info[:2]==(3,12) and sysconfig.get_platform()=='win-amd64' else '')" > "%T%\syspy.txt" 2>nul
if exist "%T%\syspy.txt" set /p SYSPY=<"%T%\syspy.txt"
if defined SYSPY if not exist "%SYSPY%" set "SYSPY="
:syspy_found
if defined SYSPY echo  Python 3.12 for the private runtime: %SYSPY%
if defined SYSPY goto :syspy_done
if exist "%D3_WORKER%" (
    echo  [note] No Python 3.12 found on this PC, but the private runtime of part A is already there.
    goto :syspy_done
)
echo.
echo  [STOP] 64-bit Python 3.12 is not installed on this PC.
echo         MostAadTech's node pack builds its own Python runtime and needs it for that
echo         ^(ComfyUI's embedded Python cannot create one^).
echo         Install the "Windows installer (64-bit)" of Python 3.12 from
echo           https://www.python.org/downloads/windows/
echo         keep "py launcher" ticked, then run this file again.
echo         With the new "Python install manager", run "py install 3.12" instead.
echo         Or run this file again and say N to part A ^(workflows 02, 03 and 04 then do not run^).
if not defined DRY goto :fail
:syspy_done

rem Free space on the ComfyUI drive against a rough total for a NEW install of what you chose.
set /a NEED10=0
if defined OPT_D3 set /a NEED10+=162
if defined OPT_VS set /a NEED10+=230
if defined OPT_UT set /a NEED10+=124
if not defined D3D_MODELS set /a NEED10+=105
if not defined D3D_MODELS if defined GET_INT8 set /a NEED10+=29
if not defined D3D_MODELS if defined GET_T2 set /a NEED10+=77
if not defined D3D_MODELS if defined GET_PIX set /a NEED10+=52
set /a NEED_GB=(NEED10+9)/10
if defined PYOK "%PY%" -I -c "import shutil,sys;free=shutil.disk_usage(sys.argv[1]).free/2**30;print(' Free disk space on the ComfyUI drive: %%.0f GB. A new install of everything you chose needs about %%s GB there.'%%(free,sys.argv[2]));sys.exit(0 if free>=float(sys.argv[2]) else 7)" "%CN%" "%NEED_GB%" 2>nul
if "%errorlevel%"=="7" (
    echo  [WARN] That may not be enough. Parts that are already installed need no space again.
    echo         A download that runs out of space stops; free some space and run this file again.
)

rem Package list of ComfyUI's Python before anything is installed.
if defined DRY goto :checks_done
if exist "%SNAP_BEFORE%" (
    echo  [keep] package list from the first run: %SNAP_BEFORE%
) else (
    "%PY%" -I -m pip freeze > "%SNAP_BEFORE%" 2>nul
    echo  [new]  %SNAP_BEFORE%
)
:checks_done
echo.

rem ---------------------------------------------------------------- 6. models for the built-in nodes
call :get "Direct3D-v3/resolve/main/clip_vision/dino_v3_vit_h_bf16.safetensors" clip_vision dino_v3_vit_h_bf16.safetensors
call :get "Direct3D-v3/resolve/main/diffusion_models/direct3d_v3_1.1_512_bf16.safetensors" diffusion_models direct3d_v3_1.1_512_bf16.safetensors
call :get "Direct3D-v3/resolve/main/diffusion_models/direct3d_v3_1.1_1024_bf16.safetensors" diffusion_models direct3d_v3_1.1_1024_bf16.safetensors
call :get "Direct3D-v3/resolve/main/diffusion_models/direct3d_v3_1.1_1536_bf16.safetensors" diffusion_models direct3d_v3_1.1_1536_bf16.safetensors
call :get "BiRefNet/resolve/main/background_removal/birefnet.safetensors" background_removal birefnet.safetensors
if defined GET_INT8 (
    call :get "Direct3D-v3/resolve/main/diffusion_models/direct3d_v3_1.1_512_int8_convrot.safetensors" diffusion_models direct3d_v3_1.1_512_int8_convrot.safetensors
    call :get "Direct3D-v3/resolve/main/diffusion_models/direct3d_v3_1.1_1024_int8_convrot.safetensors" diffusion_models direct3d_v3_1.1_1024_int8_convrot.safetensors
)
set "NEED_BASE="
if defined GET_T2 set "NEED_BASE=1"
if defined GET_PIX set "NEED_BASE=1"
if defined NEED_BASE (
    call :get "Pixal3D/resolve/main/vae/trellis_2_shape_vae_bf16.safetensors" vae trellis_2_shape_vae_bf16.safetensors
    call :get "Pixal3D/resolve/main/clip_vision/dino_v3_L_naf_fp32.safetensors" clip_vision dino_v3_L_naf_fp32.safetensors
)
if defined GET_T2 (
    call :get "TRELLIS.2/resolve/main/diffusion_models/trellis_2_int8_convrot.safetensors" diffusion_models trellis_2_int8_convrot.safetensors
    call :get "MoGe/resolve/main/geometry_estimation/moge_2_vitl_normal_fp16.safetensors" geometry_estimation moge_2_vitl_normal_fp16.safetensors
)
if defined GET_PIX (
    call :get "Pixal3D/resolve/main/diffusion_models/pixal3d_multiview_int8_convrot.safetensors" diffusion_models pixal3d_multiview_int8_convrot.safetensors
)
if not defined ANYCN goto :verify_done

rem ---------------------------------------------------------------- 7. part A: MostAadTech's Direct3D-V3 1.1 nodes
if not defined OPT_D3 goto :d3_done
echo.
echo  A. MostAadTech's Direct3D-V3 1.1 node pack ^(commit %D3_COMMIT:~0,7%^)...
call :get_pack "%D3_NAME%" "%D3_DIR%" "%D3_URL%" "%D3_NAME%-%D3_COMMIT%" "nodes.py"
if errorlevel 1 goto :fail
if exist "%D3_DIR%\setup_windows.py" goto :d3_have_pack
if defined DRY (
    echo  [would run] the pack's setup: private runtime in .runtime ^(7.7 GB^), INT8 stage models ^(5.1 GB^)
    echo              and, unless it is found, the gated image encoder DINOv3 ^(3.4 GB^)
    goto :d3_done
)
echo  [STOP] setup_windows.py is missing in %D3_DIR%
goto :fail
:d3_have_pack
rem Runtime there? In a dry run the runtime is not started, its python.exe counts as complete.
set "HAVE_RT="
if not exist "%D3_WORKER%" goto :d3_rt_checked
if defined DRY set "HAVE_RT=1" & goto :d3_rt_checked
"%D3_WORKER%" -c "import torch,triton,transformers,trimesh" >nul 2>&1
if "%errorlevel%"=="0" set "HAVE_RT=1"
:d3_rt_checked
rem Model files there? Looks where the nodes look (nodes.py _roots): an absolute path in models.json,
rem ComfyUI\models\Direct3D-V3-1.1, models\Direct3D-V3-1.1 in the node folder, and for the image encoder
rem also the Direct3D-V3 1.0 folders. Exit code: 0 = complete, 1 = the setup downloads stage models only,
rem 2 = the setup also downloads the gated image encoder (it finds none where it looks itself).
set "D3M=2"
if defined PYOK "%PY%" -I -c "import json,sys;from pathlib import Path as P;n=P(sys.argv[1]);m=P(sys.argv[2]);f=n/'models.json';j=json.loads(f.read_text(encoding='utf-8-sig')) if f.is_file() else {};a=lambda k:[P(j[k]).expanduser()] if j.get(k) and P(j[k]).expanduser().is_absolute() else [];own=n/'models'/'Direct3D-V3-1.1';R=a('model_dir')+[m/'Direct3D-V3-1.1',own];S=[own/'image_encoder',m/'Direct3D-V3'/'image_encoder',n.parent/'ComfyUI-Direct3D-V3'/'models'/'Direct3D-V3'/'image_encoder'];E=a('image_encoder')+[r/'image_encoder' for r in R]+S+[n/'models'/'Direct3D-V3'/'image_encoder'];ok=lambda e:(e/'model.safetensors').is_file() and (e/'config.json').is_file();st=[s for s in (512,1024,1536) if not any((r/x/'model.safetensors').is_file() for r in R for x in ('shape_transformers_%%d'%%s,'%%d_1.1'%%s,str(s)))];en=any(ok(e) for e in E);print(' Stage models missing: '+(' '.join(map(str,st)) or 'none')+'. Image encoder: '+('found' if en else 'missing')+'.');sys.exit(0 if en and not st else 1 if any(ok(e) for e in S) else 2)" "%D3_DIR%" "%CMODELS%" 2>nul
if defined PYOK set "D3M=%errorlevel%"
if not "%D3M%"=="0" if not "%D3M%"=="1" set "D3M=2"
if "%D3M%"=="0" if defined HAVE_RT (
    echo  [keep] private runtime and model files are complete
    goto :d3_done
)
set "SETUP_ARGS=--stage all"
if defined HAVE_RT set "SETUP_ARGS=--models-only --stage all"
if "%D3M%"=="0" set "SETUP_ARGS=--runtime-only"
if not "%D3M%"=="2" goto :d3_run
echo.
echo  LICENCE NOTICE - DINOv3
echo  Direct3D-V3 1.1, its INT8 files and these nodes are MIT licensed. The image encoder DINOv3
echo  is under Meta's DINOv3 License and is gated on Hugging Face:
echo    1. Open %DINO_PAGE%
echo    2. Sign in, read the licence and request access. Approval is manual and can take a while.
echo    3. Create a token with "Read" permission ^(Settings, Access Tokens^).
echo  The pack's setup asks for the token if this PC has no saved login. It is stored by
echo  Hugging Face's own tool in your user folder, not by this installer.
echo.
if defined DRY goto :d3_run
if defined NOPAUSE goto :d3_run
choice /c YN /n /m "  Do you have access to DINOv3 and want to download the models now? [Y/N] "
if not errorlevel 2 goto :d3_run
echo  [note] Model download of part A skipped. Run this file again once you have access.
echo         The nodes look for the files in %CMODELS%\Direct3D-V3-1.1
echo         or in %D3_DIR%\models\Direct3D-V3-1.1
if defined HAVE_RT goto :d3_done
set "SETUP_ARGS=--runtime-only"
:d3_run
if defined DRY (
    echo  [would run] the pack's setup: setup_windows.py %SETUP_ARGS%
    goto :d3_done
)
rem With the runtime in place its own python.exe may run the model download: the setup allows that.
if not defined SYSPY if defined HAVE_RT set "SYSPY=%D3_WORKER%"
if not defined SYSPY (
    echo  [STOP] 64-bit Python 3.12 is needed to build the private runtime. See the top of this file.
    goto :fail
)
echo  Running the pack's setup ^(%SETUP_ARGS%^). This takes a while...
"%SYSPY%" "%D3_DIR%\setup_windows.py" %SETUP_ARGS%
set "SETUP_RC=%errorlevel%"
if not exist "%D3_WORKER%" set "SETUP_RC=1"
if not "%SETUP_RC%"=="0" (
    echo.
    echo  [STOP] The pack's setup failed. Read the messages above.
    echo         Common causes: no access to DINOv3 yet, no internet, not enough disk space.
    echo         Run this file again to continue; finished parts are kept.
    goto :fail
)
echo  [new]  result of the pack's setup ^(%SETUP_ARGS%^) in %D3_DIR%
:d3_done

rem ---------------------------------------------------------------- 8. parts B, C, D: node packs
if not defined OPT_VS goto :vs_pack_done
echo.
echo  B. VecShape node pack ^(commit %VS_COMMIT:~0,7%^)...
call :get_pack "%VS_NAME%" "%VS_DIR%" "%VS_URL%" "%VS_NAME%-%VS_COMMIT%" "nodes.py"
if errorlevel 1 goto :fail
:vs_pack_done
if not defined OPT_WT goto :wt_pack_done
echo.
echo  C. WTiVo node pack ^(commit %WT_COMMIT:~0,7%^)...
call :get_pack "%WT_NAME%" "%WT_DIR%" "%WT_URL%" "%WT_NAME%-%WT_COMMIT%" "comfy_node.py"
if errorlevel 1 goto :fail
echo  [note] WTiVo ships binaries for RTX 50-series cards. On an RTX 20, 30 or 40 card, extract
echo         the "ForNonBlackwellgpu" archive inside its "build" folder ^(see its README^).
:wt_pack_done
if not defined OPT_UT goto :ut_pack_done
echo.
echo  D. UltraTex Modular node pack ^(commit %UT_COMMIT:~0,7%^) and ComfyUI-GGUF ^(commit %GG_COMMIT:~0,7%^)...
call :get_pack "%UT_NAME%" "%UT_DIR%" "%UT_URL%" "UltraTex-ComfyUI-nodes-%UT_COMMIT%" "extension.py"
if errorlevel 1 goto :fail
call :get_pack "%GG_NAME%" "%GG_DIR%" "%GG_URL%" "%GG_NAME%-%GG_COMMIT%" "nodes.py"
if errorlevel 1 goto :fail
:ut_pack_done

rem ---------------------------------------------------------------- 9. Python packages in ComfyUI's Python
echo.
echo  Python packages for the optional parts ^(only what is missing^)...
set "PKGS="
if defined OPT_D3 set "PKGS=%PKGS% trimesh"
if defined OPT_WT set "PKGS=%PKGS% trimesh"
if defined OPT_VS set "PKGS=%PKGS% transformers huggingface_hub skimage"
if defined OPT_UT set "PKGS=%PKGS% trimesh moderngl glcontext scipy einops psutil threadpoolctl gguf"
if not defined PYOK (
    echo  [WARN] ComfyUI's Python does not start, the packages were not checked.
    goto :pip_done
)
"%PY%" -I -c "import sys,torch;v=sys.version_info[:2];print(' ComfyUI Python %%d.%%d, PyTorch %%s'%%(v[0],v[1],torch.__version__));sys.exit(0 if v==(3,12) else 3)"
if errorlevel 3 if defined OPT_WT echo  [WARN] WTiVo's binaries are built for Python 3.12. They will not load in this ComfyUI.
if not defined OPT_UT goto :triton_done
"%PY%" -I -c "import importlib.util as u,sys;sys.exit(0 if u.find_spec('triton') else 4)"
if errorlevel 4 (
    echo  [WARN] Triton is not installed in ComfyUI's Python. UltraTex needs it for its sparse generation.
    echo         This installer does not install Triton, because its version must match your PyTorch.
    echo         See the README of the UltraTex pack for the Windows pairing.
)
:triton_done
if exist "%T%\missing.txt" del "%T%\missing.txt"
"%PY%" -I -c "import importlib.util as u,sys;n={'skimage':'scikit-image'};print(' '.join(n.get(p,p) for p in dict.fromkeys(sys.argv[1:]) if u.find_spec(p) is None))" %PKGS% > "%T%\missing.txt" 2>nul
set "MISSING="
if exist "%T%\missing.txt" set /p MISSING=<"%T%\missing.txt"
if not defined MISSING (
    echo  [keep] nothing missing
    goto :pip_done
)
echo  Missing: %MISSING%
if defined DRY (
    echo  [would install] %MISSING%  ^(after a pip dry run; stops if pip would change an installed package^)
    goto :pip_done
)
"%PY%" -I -m pip install --only-binary=:all: --dry-run %MISSING% > "%T%\dryrun.txt" 2>&1
"%PY%" -I -c "import re,sys,importlib.metadata as im;t=open(sys.argv[1],errors='ignore').read();m=re.search(r'Would install (.*)',t);w=m.group(1).split() if m else [];norm=lambda n:re.sub(r'[-_.]+','-',n).lower();have={norm(d.metadata['Name'] or '') for d in im.distributions()};chg=[x for x in w if norm(x.rsplit('-',1)[0]) in have];print(' pip would add:',' '.join(w) or '(nothing)');chg and print(' pip would CHANGE installed packages:',' '.join(chg));sys.exit(1 if chg else 0)" "%T%\dryrun.txt"
if not "%errorlevel%"=="0" (
    echo  [STOP] Installing %MISSING% would change packages that are already installed,
    echo         or the check itself failed. Nothing was installed. Install them yourself
    echo         if you accept that change:
    echo           "%PY%" -m pip install %MISSING%
    goto :fail
)
"%PY%" -I -m pip install --only-binary=:all: %MISSING%
if not "%errorlevel%"=="0" (
    echo  [STOP] pip could not install: %MISSING%
    goto :fail
)
:pip_done

rem ---------------------------------------------------------------- 10. part D: UltraTex models
if not defined OPT_UT goto :ut_models_done
echo.
echo  D. UltraTex models...
call :get_file "%CMODELS%\vae" "flux2-vae.safetensors" "%COMFYORG%/vae/flux2-vae.safetensors" ""
if errorlevel 1 goto :fail
call :get_file "%CMODELS%\text_encoders" "%QWEN_FILE%" "%QWEN_URL%" "%QWEN_SHA%"
if errorlevel 1 goto :fail
call :get_file "%CMODELS%\loras" "ultratex_flux2.safetensors" "%UTX%/flux2/lora/dit_lora.safetensors" "%LORA_SHA%"
if errorlevel 1 goto :fail
call :get_file "%CMODELS%\ultratex" "ultratex_flux2_decoder.pt" "%UTX%/flux2/decoder.pt" "%DEC_SHA%"
if errorlevel 1 goto :fail
set "HAVE_KLEIN="
if exist "%CMODELS%\diffusion_models\%KLEIN_FILE%" set "HAVE_KLEIN=1"
if exist "%CMODELS%\unet\%KLEIN_FILE%" set "HAVE_KLEIN=1"
if defined D3D_MODELS if exist "%D3D_MODELS%\diffusion_models\%KLEIN_FILE%" set "HAVE_KLEIN=1"
if defined D3D_MODELS if exist "%D3D_MODELS%\unet\%KLEIN_FILE%" set "HAVE_KLEIN=1"
if defined HAVE_KLEIN (
    echo  [keep] %KLEIN_FILE%
    goto :ut_models_done
)
echo.
echo  LICENCE NOTICE - FLUX.2 klein base 9B
echo  UltraTex paints with FLUX.2 klein base 9B from Black Forest Labs, here as a GGUF file
echo  published by unsloth. The model is under the FLUX Non-Commercial License:
echo    %KLEIN_PAGE%
echo  Read the licence yourself before you use the model or its results for paid work.
echo.
if defined DRY goto :klein_get
if defined NOPAUSE goto :klein_get
choice /c YN /n /m "  Download it now (5.2 GB)? [Y/N] "
if not errorlevel 2 goto :klein_get
echo  [note] Skipped. Download %KLEIN_FILE% yourself into
echo         %CMODELS%\diffusion_models
goto :ut_models_done
:klein_get
call :get_file "%CMODELS%\diffusion_models" "%KLEIN_FILE%" "%KLEIN_URL%" "%KLEIN_SHA%"
if errorlevel 1 goto :fail
:ut_models_done

rem ---------------------------------------------------------------- 11. part B: VecShape model
if not defined OPT_VS goto :vs_model_done
call :vecshape_model
if errorlevel 1 goto :fail
:vs_model_done

rem ---------------------------------------------------------------- 12. check the optional parts
if defined DRY goto :verify_done
echo.
echo  Checking the optional parts...
if not defined OPT_D3 goto :d3_verify_done
if not exist "%D3_WORKER%" (
    echo  [STOP] The private runtime of part A was not created: %D3_WORKER% is missing.
    echo         Run this file again and read the messages of part A.
    goto :fail
)
"%D3_WORKER%" -c "import torch,triton;print(' Direct3D-V3 1.1 runtime: PyTorch',torch.__version__,'| Triton',triton.__version__,'| CUDA available:',torch.cuda.is_available())"
if not "%errorlevel%"=="0" (
    echo  [STOP] The private runtime of part A does not start. Delete "%D3_DIR%\.runtime" and run this file again.
    goto :fail
)
:d3_verify_done
"%PY%" -I -c "import importlib.util as u,sys;m=[p for p in dict.fromkeys(sys.argv[1:]) if u.find_spec(p) is None];print(' Packages for the optional parts:','all present' if not m else 'MISSING '+' '.join(m))" %PKGS%
if defined OPT_VS if not exist "%VS_DIR%\nodes.py" echo  [WARN] VecShape nodes are missing.
if defined OPT_VS if not exist "%CMODELS%\VecShape_int8\dit\model.safetensors" echo  [note] VecShape model: not there. Set the coarse-mesh switch of the workflows to TRELLIS.2 until it is.
if defined OPT_WT if not exist "%WT_DIR%\comfy_node.py" echo  [WARN] WTiVo nodes are missing.
if defined OPT_UT if not exist "%UT_DIR%\extension.py" echo  [WARN] UltraTex Modular nodes are missing.
if defined OPT_UT if not exist "%GG_DIR%\nodes.py" echo  [WARN] ComfyUI-GGUF nodes are missing.
"%PY%" -I -m pip freeze > "%SNAP_AFTER%" 2>nul
fc "%SNAP_BEFORE%" "%SNAP_AFTER%" >nul 2>&1
if errorlevel 1 (
    echo  ComfyUI's package list changed since the first run. Added or changed lines:
    "%PY%" -I -c "import sys;a=set(open(sys.argv[1],errors='ignore').read().split());[print('    +',l) for l in open(sys.argv[2],errors='ignore').read().split() if l not in a]" "%SNAP_BEFORE%" "%SNAP_AFTER%"
    echo  Full lists: %SNAP_BEFORE%
    echo              %SNAP_AFTER%
) else (
    echo  ComfyUI's own Python packages: unchanged.
)
:verify_done

rem ---------------------------------------------------------------- 13. workflows and sample images
echo.
set "WF_MISSING="
set "WF_SRC="
if exist "%~dp0workflows\PixelArtistry_Direct3D11_01_Full_Quality.json" set "WF_SRC=%~dp0workflows"
if not defined WF_SRC if exist "%~dp0..\workflows\PixelArtistry_Direct3D11_01_Full_Quality.json" set "WF_SRC=%~dp0..\workflows"
set "WF_DST=%COMFY%\user\default\workflows\PixelArtistry_Direct3D11"
if not defined DRY if not exist "%WF_DST%" mkdir "%WF_DST%"
if not defined WF_SRC goto :wf_fetch
for %%F in ("%WF_SRC%\PixelArtistry_Direct3D11_0*.json") do call :copy_new "%%~fF" "%WF_DST%\%%~nxF"
goto :wf_done
:wf_fetch
rem Only the .bat was downloaded (for example into Add-Ons): fetch the workflows from the repository.
echo  [note] No workflows folder next to this file: getting the six workflows from GitHub.
for %%N in (00_Grey_Clay_Image 01_Full_Quality 02_Pixal3D_MultiView 03_Low_VRAM 04_Watertight_Texture 05_Native_Single_or_MultiView) do call :get_workflow "PixelArtistry_Direct3D11_%%N.json"
if defined WF_MISSING (
    echo  [WARN] Not all workflows could be downloaded. Get them from the "workflows" folder of
    echo         %WF_REPO%
    echo         and put them into %WF_DST%
)
:wf_done
if exist "%~dp0input" (
    for %%F in ("%~dp0input\*.png") do call :copy_new "%%~fF" "%COMFY%\input\%%~nxF"
) else (
    echo  [note] No input folder next to this file: the sample images were not copied.
    echo         They are in the "input" folder of %WF_REPO%
)

echo.
if defined FAILED (
    echo  [FAIL] At least one download failed or one link did not answer. Run this file again:
    echo         finished files are kept.
    goto :fail
)
if defined DRY (
    echo  Dry run finished: nothing was downloaded, installed or copied.
) else (
    echo  Done. Start ComfyUI and open Workflows, PixelArtistry_Direct3D11.
    echo  Workflow 00 ^(Grey Clay Image^) needs the Qwen Image 2.1 files, which this script does not download.
    echo  If ComfyUI lists missing models when you load it, get them from huggingface.co/Comfy-Org/Qwen-Image-2.1
)
echo.
echo  HOW TO UNDO
echo    Close ComfyUI, then delete the files and folders marked [new] above.
if not defined ANYCN (
    echo    Nothing else was changed: no Python packages, no custom nodes, no settings.
    goto :undo_done
)
echo    Node folders of the optional parts, in %CN%:
if defined OPT_D3 echo      %D3_NAME%   ^(holds its private runtime, and its models unless they were elsewhere^)
if defined OPT_VS echo      %VS_NAME%
if defined OPT_WT echo      %WT_NAME%
if defined OPT_UT echo      %UT_NAME%
if defined OPT_UT echo      %GG_NAME%   ^(shared with other workflows: delete it only if you do not use it elsewhere^)
echo    Packages this installer added to ComfyUI's Python are the "+" lines above.
echo    Remove one with:  "%PY%" -m pip uninstall NAME
if defined OPT_UT echo    UltraTex models in %CMODELS%: flux2-vae, %QWEN_FILE%, ultratex_flux2*, %KLEIN_FILE%
if defined OPT_VS echo    The VecShape model is the folder %CMODELS%\VecShape_int8
echo    Optional: the workflows in %WF_DST%
echo    and the two package lists direct3d-v3-1.1_pip_*.txt in %ROOT%
if defined OPT_D3 echo    A Hugging Face login stays saved in your user folder; remove it with "hf auth logout".
echo    Nothing else was changed.
:undo_done
echo.
if not defined NOPAUSE pause
exit /b 0

rem ---------------------------------------------------------------- helpers
:get
set "DST=%MODELS%\%~2\%~3"
if exist "%DST%" (
    echo  [keep] %~2\%~3
    goto :eof
)
if exist "%COMFY%\models\%~2\%~3" (
    echo  [keep] %~2\%~3  ^(in ComfyUI\models^)
    goto :eof
)
if defined DRY (
    curl -sIL --fail -o nul "%HF%/%~1"
    if errorlevel 1 (echo  [FAIL] link does not answer: %~1 & set "FAILED=1") else (echo  [would download] %~2\%~3)
    goto :eof
)
if not exist "%MODELS%\%~2" mkdir "%MODELS%\%~2"
echo  [download] %~2\%~3
curl -L --fail --retry 3 -C - -o "%DST%.part" "%HF%/%~1"
if errorlevel 1 (
    echo  [FAIL] %~3  ^(the partial file is kept and continues next time^)
    set "FAILED=1"
    goto :eof
)
move /y "%DST%.part" "%DST%" >nul
echo  [new]  %DST%
goto :eof

:copy_new
if exist "%~2" (
    echo  [keep] %~nx2
    goto :eof
)
if defined DRY (
    echo  [would copy] %~nx2
    goto :eof
)
copy /y "%~1" "%~2" >nul
echo  [new]  %~2
goto :eof

rem ==========================================================================
:get_workflow
rem %1 = file name. Never overwrites a workflow that is already there; sets WF_MISSING on a failed download.
if exist "%WF_DST%\%~1" (
    echo  [keep] %~1
    exit /b 0
)
if defined DRY (
    curl -sIL --fail -o nul "%WF_URL%/%~1"
    if errorlevel 1 (echo  [FAIL] link does not answer: %WF_URL%/%~1 & set "WF_MISSING=1" & set "FAILED=1") else (echo  [would download] %~1)
    exit /b 0
)
curl -L --fail -s -o "%WF_DST%\%~1.part" "%WF_URL%/%~1"
if errorlevel 1 (
    echo  [FAIL] could not download %~1
    if exist "%WF_DST%\%~1.part" del "%WF_DST%\%~1.part"
    set "WF_MISSING=1"
    exit /b 0
)
move /y "%WF_DST%\%~1.part" "%WF_DST%\%~1" >nul
echo  [new]  %WF_DST%\%~1
exit /b 0

rem ==========================================================================
:get_pack
rem %1 = name, %2 = target folder, %3 = archive URL, %4 = folder name inside the archive, %5 = file that proves a complete install
rem Never overwrites: a complete folder is kept, an incomplete one stops the installer.
if exist "%~2\%~5" (
    echo  [keep] custom_nodes\%~1
    exit /b 0
)
if exist "%~2" (
    echo  [STOP] %~2 exists but is not a complete install.
    echo         Rename or delete that folder yourself, then run this file again.
    if defined DRY exit /b 0
    exit /b 1
)
if defined DRY (
    curl -sIL --fail -o nul "%~3"
    if errorlevel 1 (echo  [FAIL] link does not answer: %~3 & set "FAILED=1") else (echo  [would install] custom_nodes\%~1)
    exit /b 0
)
curl -L --fail -s -o "%T%\%~1.zip" "%~3"
if errorlevel 1 (
    echo  [STOP] Download of %~1 failed. Check your internet connection.
    exit /b 1
)
rem Unpack on the ComfyUI drive: "move" cannot move a folder to another drive.
if exist "%UNZ%" rmdir /s /q "%UNZ%"
mkdir "%UNZ%"
tar -xf "%T%\%~1.zip" -C "%UNZ%"
if not exist "%UNZ%\%~4\%~5" (
    echo  [STOP] The archive of %~1 has an unexpected layout. Nothing was installed.
    rmdir /s /q "%UNZ%"
    exit /b 1
)
move "%UNZ%\%~4" "%~2" >nul
rmdir /s /q "%UNZ%"
if not exist "%~2\%~5" (
    echo  [STOP] Could not move %~1 into custom_nodes.
    exit /b 1
)
echo  [new]  %~2
exit /b 0

rem ==========================================================================
:get_file
rem %1 = target folder, %2 = file name, %3 = URL, %4 = SHA-256 or empty. Keeps a file that is already there.
if exist "%~1\%~2" (
    echo  [keep] %~2
    exit /b 0
)
rem With D3D_MODELS set, a file in the same sub-folder there counts too (ComfyUI reads both).
if defined D3D_MODELS if /i "%~dp1"=="%CMODELS%\" if exist "%D3D_MODELS%\%~nx1\%~2" (
    echo  [keep] %~2  ^(in D3D_MODELS^)
    exit /b 0
)
if defined DRY (
    curl -sIL --fail -o nul "%~3"
    if errorlevel 1 (echo  [FAIL] link does not answer: %~3 & set "FAILED=1") else (echo  [would download] %~2)
    exit /b 0
)
if not exist "%~1" mkdir "%~1"
echo  [download] %~2
curl -L --fail -# -o "%~1\%~2.part" "%~3"
if errorlevel 1 (
    echo  [STOP] Download of %~2 failed.
    if exist "%~1\%~2.part" del "%~1\%~2.part"
    exit /b 1
)
if "%~4"=="" goto :get_file_ok
"%PY%" -I -c "import hashlib,sys;h=hashlib.sha256();f=open(sys.argv[1],'rb');[h.update(b) for b in iter(lambda:f.read(1<<20),b'')];sys.exit(0 if h.hexdigest()==sys.argv[2] else 1)" "%~1\%~2.part" "%~4"
if not "%errorlevel%"=="0" (
    echo  [STOP] %~2 does not match the tested file ^(SHA-256^). It was not kept.
    del "%~1\%~2.part"
    exit /b 1
)
:get_file_ok
move "%~1\%~2.part" "%~1\%~2" >nul
echo  [new]  %~1\%~2
exit /b 0

rem ==========================================================================
:vecshape_model
rem Makes models\VecShape_int8 for the coarse-mesh switch in workflows 01, 03 and 04. Downloads the original
rem model once (17.4 GB, checked by SHA-256), converts it with the nodes' own tools\quantize_vecshape.py
rem and deletes the original afterwards. The VAE goes into "vea", the folder name the script and the
rem nodes expect (the Hugging Face repo calls it vae_decoder, and the script fails on that name).
echo.
echo  B. VecShape model ^(INT8^)...
set "VS_DST=%CMODELS%\VecShape_int8"
set "VS_SRC=%CMODELS%\_VecShape_original"
if exist "%VS_DST%\dit\model.safetensors" if exist "%VS_DST%\vea\model.safetensors" (
    echo  [keep] VecShape_int8
    exit /b 0
)
if exist "%VS_DST%" (
    echo  [STOP] %VS_DST% exists but is not a complete VecShape model.
    echo         Rename or delete that folder yourself, then run this file again.
    if defined DRY exit /b 0
    exit /b 1
)
call :get_file "%VS_SRC%" "model_index.json" "%VS_HF%/model_index.json" ""
if errorlevel 1 exit /b 1
call :get_file "%VS_SRC%" "config.json" "%VS_HF%/config.json" ""
if errorlevel 1 exit /b 1
call :get_file "%VS_SRC%" "LICENSE" "%VS_HF%/LICENSE" ""
if errorlevel 1 exit /b 1
call :get_file "%VS_SRC%\dit" "config.json" "%VS_HF%/dit/config.json" ""
if errorlevel 1 exit /b 1
call :get_file "%VS_SRC%\vea" "config.json" "%VS_HF%/vae_decoder/config.json" ""
if errorlevel 1 exit /b 1
call :get_file "%VS_SRC%\vea" "model.safetensors" "%VS_HF%/vae_decoder/model.safetensors" "%VS_VAE_SHA%"
if errorlevel 1 exit /b 1
call :get_file "%VS_SRC%\dit" "model.safetensors" "%VS_HF%/dit/model.safetensors" "%VS_DIT_SHA%"
if errorlevel 1 exit /b 1
if defined DRY (
    echo  [would convert] the 17.4 GB download to models\VecShape_int8 ^(4.7 GB^) and delete the download
    exit /b 0
)
if not exist "%VS_DIR%\tools\quantize_vecshape.py" (
    echo  [STOP] tools\quantize_vecshape.py is missing in %VS_DIR%
    echo         The download is kept in %VS_SRC%
    exit /b 1
)
echo  Converting to INT8 ^(a few minutes^)...
if exist "%VS_DST%_part" rmdir /s /q "%VS_DST%_part"
"%PY%" -I "%VS_DIR%\tools\quantize_vecshape.py" "%VS_SRC%" "%VS_DST%_part"
if not "%errorlevel%"=="0" (
    echo  [STOP] The VecShape conversion failed. The download is kept in %VS_SRC%,
    echo         so running this file again does not download it a second time.
    if exist "%VS_DST%_part" rmdir /s /q "%VS_DST%_part"
    exit /b 1
)
move "%VS_DST%_part" "%VS_DST%" >nul
if not exist "%VS_DST%\dit\model.safetensors" (
    echo  [STOP] Could not move the VecShape model into %VS_DST%.
    exit /b 1
)
rmdir /s /q "%VS_SRC%"
echo  [new]  %VS_DST%  ^(the 17.4 GB original was deleted^)
exit /b 0

:fail
echo.
echo  Installation stopped.
echo.
if not defined NOPAUSE pause
exit /b 1
