@echo off
rem CUSTOM launcher: laptop-fork build based on Vodka v0.7.6 (D:\vodka\vodka-custom.exe).
rem Normal launcher (official v0.7.3, 1680x1050, RT off) stays vodka-series-s.cmd.
rem Any LARP_ value already set (e.g. by vodka-profile.cmd tests) wins over the defaults below.
cd /d D:\vodka
if not exist D:\vodka-cache mkdir D:\vodka-cache
set LARP_CACHE_DIR=D:\vodka-cache
set LARP_DATA_DIR=C:\Users\laxme\AppData\Local\CNF-Larp-Community\data
set LARP_DLSS_PATH=D:\vodka\dlss
set LARP_STREAMLINE_DIR=D:\vodka\streamline
set LARP_FSR_PATH=D:\vodka\fsr

rem ---- Picture ----
rem Always log hitches so stutters can be diagnosed afterwards
if not defined LARP_LOG_FILE set LARP_LOG_FILE=D:\vodka-profiles\play-latest.log
if not defined LARP_HITCH_MS set LARP_HITCH_MS=60
if not defined LARP_RESOLUTION set LARP_RESOLUTION=1920x1200
rem DLSS render scale: 0.5 performance, 0.58 balanced, 0.667 quality
if not defined LARP_UPSCALER_SCALE set LARP_UPSCALER_SCALE=0.667
set LARP_UPSCALER=dlss
set LARP_DLSS_PRESET=K
rem NVIDIA's DLSS texture LOD advice: textures picked for the output size, not the low render size
if not defined LARP_MIP_BIAS set LARP_MIP_BIAS=auto
set LARP_SHARPENER=rcas
set LARP_SHARPENING=0.6
if not defined LARP_TEXTURE_DETAIL set LARP_TEXTURE_DETAIL=0
set LARP_DEPTH_OF_FIELD=0
set LARP_VIGNETTE=0
set LARP_AIM_VIGNETTE=0
set LARP_DARK_EDGES=0
rem Ray tracing ON (no indoor light leaks). To test off: set LARP_RT=off before launching.

rem ---- Frame pacing ----
set LARP_FRAME_RATE=30
set LARP_FRAME_GENERATION=off
set LARP_FRAME_GENERATOR=dlss
set LARP_NO_TEARING=1
set LARP_REFLEX=on

rem ---- CPU (tuned 2026-12-17 by profiling) ----
set LARP_THIN_CORES=fast
set LARP_ASYNC_COMPUTE=on
set LARP_LIGHTING_SPLIT=0
set LARP_P11_SPLIT=0
rem LARP_DEFER_LISTS left at the 0.7.6 default (on, +6.8%% city fps); 0.7.6 fixes the driving freeze it worked around.

rem ---- World load ----
set LARP_CROWD_DENSITY=40%%
set LARP_TRAFFIC_DENSITY=40%%
set LARP_DRAW_SCALE=70%%

rem ---- Memory ----
rem LARP_ALIAS_SHARE left unset: Vodka shares aliased memory automatically on cards under 10 GB (was forced off).

"D:\vodka\vodka-custom.exe" run "H:\Grand Theft Auto VI\game\game_scarlett_master.exe" --execute --console series-s --stream-budget 1300
echo exit %ERRORLEVEL%
pause
