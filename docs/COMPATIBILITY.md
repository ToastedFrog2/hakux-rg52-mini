# Compatibility

The port targets the RK3562 with Cortex-A53 CPUs, Mali-G52 graphics, 2 GB of
RAM, and a portrait-mounted 720 × 1280 panel. It uses stock EmuELEC SDL2
input and audio, with a direct Vulkan swapchain. Other devices and operating
systems may use different drivers, display orientation, or controls.

The Linux port has been exercised with an Xbox graphics test program and
Need for Speed Underground 2. Earlier on-device checks reached the title
screen and a circuit race, with the overlay and exit controls working.
The v0.1.1 package uses the same emulator binary as v0.1.0. The Ports installer
flow was checked in a host fixture.
The v0.1.2 emulator is derived from the newer installed handheld build; see
the [release notes](RELEASES.md) for its changes and verification limits.
Frame rates in demanding games are limited by guest CPU emulation as well
as rendering and thermal throttling. Expect variable frame rates, and test
compatibility on a per-game basis.

A smaller render scale can reduce GPU work. Display frame skip omits final
display updates while the game and renderer continue their work.
