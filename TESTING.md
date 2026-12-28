# Testing

Run the headless import and tests as shown in README.md. The test runner generates 10,000 chunks across four characters, checks determinism, connectivity, fallback and moving envelopes, and exercises actual CharacterBody2D movement in a physics fixture. It also checks score, mist bounds, settings and achievement persistence, and repeated rebasing. Test profiles use a separate user file.

The exported-game capture driver is invoked with

    InfiniteTower.exe -- --qa-capture --capture-dir=C:/path/to/existing/folder

It uses normal input actions to play and writes rendered menu, gameplay, Ironworks, guardian, Overgrown Sanctum and pause screenshots. This mode uses an isolated in-memory profile. The ordinary game never starts it without the flag.

## Windows verification

Godot 4.4.1 passed 30,041 checks across 10,000 generated chunks. The tests exercise real physics, all four character jumps, projectile timing, moving and collapsing platforms, save recovery and chunk rebasing. A separate simulated rebase reached a 2.4-billion-meter coordinate without growing the active chunk window.

The extracted Windows ZIP launched on Windows 11 with the NVIDIA RTX 4050 OpenGL Compatibility renderer. Automated input reached 335 meters in Standard mode, including a guardian encounter. The capture reported 60.0 FPS at the endpoint. Process sampling every 150 ms recorded a peak working set of 196.6 MiB and peak private memory of 209.8 MiB over 57.5 seconds. These are local observations from one run. Screenshots and metrics are in docs/screenshots/.

The package exited with code 0 and no runtime errors in the captured log. The archive checksum is recorded in dist/SHA256SUMS.txt.

Controller hardware, manual mouse and keyboard navigation, and subjective movement feel still require human verification. The capture driver uses simulated input actions. Frame rate is a short local observation and is not a performance guarantee.
