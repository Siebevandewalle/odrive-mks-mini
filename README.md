# ODrive firmware 0.5.1 for the MKS ODrive MINI

This fork builds ODrive firmware for the MKS ODrive MINI: a single-axis ODrive v3.6 clone (56 V)
with an onboard AS5047P encoder. Branch `mks-mini` is:

1. Official ODrive `fw-v0.5.1`.
2. Makerbase's MINI changes, copied from their 0.5.1-20250326 source
   (`Firmware/MotorControl/main.cpp` and `encoder.cpp`): only axis 0's motor driver is set up,
   and the AS5047P is ready at boot, keeps its calibration and skips the parity check.
3. `Firmware/tup.config` for board version v3.6-56V.

4. Two CAN commands that set the controller gains while running (see below).

Built without step 4, the firmware is byte for byte Makerbase's build, apart from the version
number: theirs reports 0.0.0 (built without git history), this one 0.5.1-dev.

## CAN commands for the gains

The same ids and layout as official ODrive 0.5.6 (where they appeared in 0.5.4), so a client
written for 0.5.6 sends them the same way:

| id | name | bytes 0-3 | bytes 4-7 |
|---|---|---|---|
| 0x01A | Set Pos Gain | `pos_gain` (float32) | |
| 0x01B | Set Vel Gains | `vel_gain` (float32) | `vel_integrator_gain` (float32) |

The arbitration id is `node_id << 5 | id`, as for every CAN Simple message; floats are
little-endian.

What they mean, in position control: the controller computes
`vel_des = pos_gain * (input_pos - pos) + input_vel` and
`torque = vel_gain * (vel_des - vel) + integrator + input_torque`. So, at the motor:

- stiffness is `pos_gain * vel_gain` (Nm/turn);
- damping is `vel_gain` (Nm/(turn/s));
- the integrator adds `vel_integrator_gain` (Nm/(turn/s * s)): a slow pull back to the target.

Unlike 0.5.6, a frame is ignored when it is a remote request (RTR), is too short (4 bytes for
Set Pos Gain, 8 for Set Vel Gains), or holds a negative or non-finite gain. A NaN or negative
gain would make the controller unstable. Set Vel Gains sets both gains or neither. There is no
reply: read the gains back over USB (`odrivetool`) to check.

Worth knowing when using them:

- The controller reads the gains every cycle (8 kHz), so a new gain applies at once.
- They are not saved: a reboot restores the saved configuration. But `save_configuration()`
  over USB saves whatever gains are active at that moment.
- `vel_gain = 0` removes all position and velocity torque, whatever `pos_gain` is: the
  axis then gives only `input_torque` plus the integrator's torque.
- Setting `vel_integrator_gain` to 0 freezes the integrator's torque at its current value; it
  does not clear it. It clears when closed-loop control starts, and while in torque control.
- Only these two commands were added: the other CAN messages are those of 0.5.1
  (`docs/can-protocol.md`).

## Build

Needs only Docker. The container has the tools of 2020: Ubuntu 20.04, tup, Python 3.8, and
Arm GCC 7-2018-q2-update (the compiler Makerbase used).

    ./mks-mini/build.sh

The firmware lands in `Firmware/build/ODriveFirmware.hex`.

## Flash

Done this way on both boards of the leg, with odrivetool 0.5.1 (`pip install odrive==0.5.1.post0`)
on Linux. It keeps the configuration and calibration: the firmware ends at 0x08038F58, the
configuration lives in the last two flash sectors (from 0x080C0000), and odrivetool only erases the
sectors the firmware covers. This firmware reads the stored configuration unchanged: its
configuration structures are those of Makerbase's 0.5.1.

1. Back up the configuration over USB, as a record and a way back:
   `odrivetool backup-config board-before.json`.
2. Enter DFU mode with the board's DFU switch: power off, switch to DFU, power on.
   `lsusb` then shows `0483:df11 STMicroelectronics STM Device in DFU Mode`.
   (Entering DFU mode from software, which `odrivetool dfu` tries on a running board, does not
   work on the MINI: it restarts into its firmware.)
3. Flash. odrivetool 0.5.1 uses `fractions.gcd`, which Python 3.9 removed; on a newer Python,
   start it with `math.gcd` in its place:

       python -c 'import fractions, math, runpy, shutil, sys; fractions.gcd = math.gcd; sys.argv[0] = "odrivetool"; runpy.run_path(shutil.which("odrivetool"), run_name="__main__")' \
           dfu Firmware/build/ODriveFirmware.hex

   It asks three questions, all safe to answer `y`:
   - "DFU mode is not supported on board version 3.4 or earlier": the MINI's one-time-programmable
     memory holds no board version. The warning is about v3.4 hardware; the MINI is a v3.6 design.
   - "The configuration cannot be backed up because the device is already in DFU mode": flashing
     does not erase it.
   - "same version as the firmware on the device": odrivetool cannot read the version of a hex
     file, and Makerbase's build reports 0.0.0.

   Wait for `Verifying... done`.
4. Switch back to RUN and power-cycle.
5. Check: `odrivetool backup-config board-after.json`, then compare
   `diff <(python3 -m json.tool --sort-keys board-before.json) <(python3 -m json.tool --sort-keys board-after.json)`:
   no output. In odrivetool, `odrv0.fw_version_minor` is now 5 (Makerbase's build reports 0.0.0).

To test the gain commands without motion, leave the axis idle, send a frame from a Linux CAN
interface and read the value back over USB, for node 1:
`cansend can0 03A#00002041` sets `pos_gain` to 10.0, `cansend can0 03B#CDCCCC3DCDCC4C3E` sets
`vel_gain` 0.1 and `vel_integrator_gain` 0.2. `odrv0.reboot()` restores the saved gains.

To roll back, flash Makerbase's `MKS_ODrive_MINI_0_5_1_20250326.hex` (in their MKS-ODrive repo)
the same way. If the configuration ever is lost, `odrivetool restore-config board-before.json`,
then `odrv0.save_configuration()` with the axis idle.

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
