# Laptop launcher (RTX 5070 Laptop 8 GB, Core Ultra 7 255HX)

- `vodka-custom.cmd` - main launcher: 1920x1200, DLSS Quality (0.667) preset K, RCAS 0.6, full textures, 30 fps cap, no tearing, Reflex, ray tracing on, crowd/traffic 40%, stream budget 1300 MB, hitch logging to `play-latest.log`.
- `vodka-series-s.cmd` - default entry, calls `vodka-custom.cmd`.
- `profiling/` - benchmark, recording and log-analysis PowerShell scripts.

Stutter fix was hardware-side (Legion Toolkit): CPU long-term 90 W, temp limit 95 C, GPU TGP 80 W, aggressive fans.
Paths (D:\vodka, H:\ game drive) are machine-specific; edit before use.
