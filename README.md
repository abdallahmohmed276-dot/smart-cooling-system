# Smart Cooling System

Closed-loop thermal control model built in MATLAB/Simulink: a PI controller drives a cooling fan to hold a thermal system at a 5 °C reference against a step heat disturbance.

![Smart Cooling System model open in Simulink](smart-cooling-model.jpg)

## Overview

- **Plant:** first-order thermal model, transfer function 1 / (500s + 2)
- **Controller:** PI on the temperature error (P = 0.15, I = 0.003)
- **Actuator:** fan command clamped to [0, 1] by a saturation block, then scaled by a gain of 30
- **Disturbance:** +20 heat step injected at t = 1 s
- **Setpoint:** 5 °C
- **Simulation:** 2000 s with the ode45 solver

The model is built programmatically by the script in this repo, so the whole structure is reproducible from source instead of living only inside the binary model file.

## Model structure

| Block | Type | Role |
| --- | --- | --- |
| `Reference_Temperature` | Constant | Setpoint, value 5 |
| `Error` | Sum (+-) | Measured temperature minus setpoint (reference into the - port, feedback into the + port) |
| `PI_Controller` | PID Controller | P = 0.15, I = 0.003, D = 0 |
| `Fan_Limit` | Saturation | Fan command clamped to [0, 1] |
| `Fan_Cooling` | Gain | Turns the limited command into cooling effort (gain 30) |
| `Heat_Disturbance` | Step | 0 before t = 1 s, 20 after |
| `Net_Heat` | Sum (+-) | Disturbance minus cooling effort |
| `Thermal_System` | Transfer Fcn | 1 / (500s + 2) |
| `Temperature_Scope` | Scope | Live trace during the simulation |
| `Temperature_Data` | To Workspace | Logs the response as `temperature_data` |

Signal path: `Reference_Temperature -> Error -> PI_Controller -> Fan_Limit -> Fan_Cooling -> Net_Heat -> Thermal_System -> Error`, with the step disturbance summed into `Net_Heat` and the plant output branched to the scope and the workspace variable.

Sign convention: the reference enters the `Error` block's - port and the measured temperature its + port, so the error is measured temperature minus setpoint. Cooling is subtracted at `Net_Heat`, which makes that sign negative feedback: running hotter than the target raises the fan command, and the extra cooling pulls the temperature back down.

## Parameters

| Parameter | Value |
| --- | --- |
| Thermal model coefficients (C, H) | C = 500, H = 2 |
| Fan cooling gain | 30 |
| Controller proportional gain (Kp) | 0.15 |
| Controller integral gain (Ki) | 0.003 |
| Heat disturbance | +20 at t = 1 s |
| Reference temperature | 5 °C |
| Stop time | 2000 s |
| Solver | ode45 |

## Results

![Smart Cooling System response](smart-cooling-response.jpg)

*Response plotted in MATLAB from this model's simulation.*

![Temperature trace in the Scope](smart-cooling-scope.jpg)

*Temperature_Scope output from the same run.*

The temperature starts at 0, climbs through the 5 °C setpoint while the fan saturates at 1, overshoots to about 7.65 °C at 373 s, and settles back to the 5 °C target well inside the 2000 s run.

## Files

| File | Description |
| --- | --- |
| `Smart_Cooling_System.slx` | Simulink model |
| `build_smart_cooling_system.m` | Script that rebuilds the model, simulates it and plots the response |
| `smart-cooling-model.jpg` | Model open in Simulink |
| `smart-cooling-response.jpg` | Closed-loop response figure |
| `smart-cooling-scope.jpg` | Scope output |

GitHub cannot preview Simulink files, which is why a screenshot of the model is included above.

## How to run

Requires MATLAB with Simulink (base Simulink only, no extra toolboxes).

**Option 1, open the model:** open `Smart_Cooling_System.slx` in Simulink and press Run. The trace appears in `Temperature_Scope` and the response is logged to the workspace as `temperature_data`.

**Option 2, rebuild from script:** put the folder on the MATLAB path and run `build_smart_cooling_system.m`. The script creates the model from scratch, simulates it, opens the scope and plots the response against the 5 °C target line. Note that it deletes and recreates `Smart_Cooling_System.slx` as part of the build.
