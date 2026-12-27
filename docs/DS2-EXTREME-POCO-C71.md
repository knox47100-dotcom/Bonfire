# DS2 Extreme profile — POCO C71

Branch: `perf/ds2-extreme-poco-c71`

## Implemented in this branch

- DS2's own render target defaults to **640×360 (360p)** instead of 1280×720. This reduces the game's render-target and post-processing pixel workload to one quarter of 720p, assuming the game accepts the configured size.
- The existing DS2 GPU-wait hook remains enabled by default. It sleeps briefly instead of busy-spinning while waiting for command-processor progress; this is intended to reduce CPU contention, not to guarantee a higher frame rate.
- The existing width/height cvars remain available: `ds2_render_height` accepts 360–720 and `ds2_render_width` accepts 480–1280. A height of 360 with the default 16:9 width resolves to 640×360.

## Not implemented / not safe to claim

This branch does **not** yet disable grass, vegetation, shadow maps, reflections, particles, fog, or distant-world updates. The repository-visible DS2 hooks do not expose verified game controls for those systems. Disabling guessed PPC functions or Vulkan draw calls could remove enemy/player rendering, break boss arenas, corrupt depth, or crash the game. No speculative hooks were added.

## Build requirements

The repository does not include the ReXGlue SDK, generated DS2 C++ sources, or the user's game executable. Build on Linux x86-64 with JDK 17, Android SDK/NDK, the pinned SDK checkout, and the user's own matching DS2 `Default.xex` in `assets/ds2/`. Then run:

```bash
bash tools/build-poco-c71-ds2-debug.sh
```

The script performs SDK setup, DS2 code generation, and the DS2-only Debug APK build. It stops if the required game XEX or toolchain is missing.

## Validation status

Source change committed. **Not compiled, not installed, and not benchmarked on a POCO C71.** The 360p default is a performance experiment, not a promise of a specific FPS. Keep the original branch/build available to roll back if HUD scaling, text, or image quality is unacceptable.
