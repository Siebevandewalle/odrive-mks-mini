# ODrive firmware 0.5.1 for the MKS ODrive MINI

This fork builds ODrive firmware for the MKS ODrive MINI: a single-axis ODrive v3.6 clone (56 V)
with an onboard AS5047P encoder. Branch `mks-mini` is:

1. Official ODrive `fw-v0.5.1`.
2. Makerbase's MINI changes, copied from their 0.5.1-20250326 source
   (`Firmware/MotorControl/main.cpp` and `encoder.cpp`): only axis 0's motor driver is set up,
   and the AS5047P is ready at boot, keeps its calibration and skips the parity check.
3. `Firmware/tup.config` for board version v3.6-56V.

So, so far, the same firmware Makerbase ships. Planned on top: CAN commands that set the
controller gains (Set_Pos_Gain 0x1A and Set_Vel_Gains 0x1B, as in official 0.5.6).

## Build

Needs only Docker. The container has the tools of 2020: Ubuntu 20.04, tup, Python 3.8, and
Arm GCC 7-2018-q2-update (the compiler Makerbase used).

    ./mks-mini/build.sh

The firmware lands in `Firmware/build/ODriveFirmware.hex`.

## Flash

Not yet tried on a board from this repo. The plan: back up the configuration
(`odrivetool backup-config`), flash in DFU mode (`odrivetool dfu Firmware/build/ODriveFirmware.hex`),
restore it (`odrivetool restore-config`). To roll back, flash Makerbase's original
`MKS_ODrive_MINI_0_5_1_20250326.hex` the same way.

---

*The upstream ODrive README follows.*

![ODrive Logo](https://static1.squarespace.com/static/58aff26de4fcb53b5efd2f02/t/59bf2a7959cc6872bd68be7e/1505700483663/Odrive+logo+plus+text+black.png?format=1000w)

This project is all about accurately driving brushless motors, for cheap. The aim is to make it possible to use inexpensive brushless motors in high performance robotics projects, like [this](https://www.youtube.com/watch?v=WT4E5nb3KtY).

| Branch | Build Status |
|--------|--------------|
| master | [![Build Status](https://travis-ci.org/madcowswe/ODrive.png?branch=master)](https://travis-ci.org/madcowswe/ODrive) |
| devel  | [![Build Status](https://travis-ci.org/madcowswe/ODrive.png?branch=devel)](https://travis-ci.org/madcowswe/ODrive) |

[![pip install odrive (nightly)](https://github.com/madcowswe/ODrive/workflows/pip%20install%20odrive%20(nightly)/badge.svg)](https://github.com/madcowswe/ODrive/actions?query=workflow%3A%22pip+install+odrive+%28nightly%29%22)

Please refer to the [Developer Guide](https://docs.odriverobotics.com/developer-guide) to get started with ODrive firmware development.


### Repository Structure
 * **Firmware**: ODrive firmware
 * **tools**: Python library & tools
 * **docs**: Documentation

### Other Resources

 * [Main Website](https://www.odriverobotics.com/)
 * [User Guide](https://docs.odriverobotics.com/)
 * [Forum](https://discourse.odriverobotics.com/)
 * [Chat](https://discourse.odriverobotics.com/t/come-chat-with-us/281)
