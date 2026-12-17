# Design Document: Traffic-Light Controller + Mod-N Counter

## 1. Overview
A two-way intersection traffic-light controller built around a reusable parameterized mod-N counter. The counter is used twice: as a clock divider (system clock → 1 Hz tick) and as a per-state timer.

## 2. Requirements
- R1: North–South (NS) and East–West (EW) never show green/yellow at the same time.
- R2: Cycle: NS green → NS yellow → all red → EW green → EW yellow → all red.
- R3: Durations configurable (defaults: green 30 s, yellow 4 s, all-red 2 s).
- R4: Async active-low reset to a safe state (all red).
- R5: Mod-N counter reusable with any N ≥ 2.

## 3. Architecture
```
clk ─► [mod-N counter, N=CLK_HZ] ─tick─► [Traffic FSM] ─► ns[2:0], ew[2:0]
                                              ▲   │
                              [mod-N timer, N=max duration] (en=tick, clr=done)
```

## 4. Modules
### 4.1 `modn_counter`
| Port | Dir | Description |
|---|---|---|
| clk, rst_n | in | clock, async active-low reset |
| en | in | count enable |
| clr | in | synchronous clear (priority over en) |
| count[W-1:0] | out | W = ⌈log2 N⌉ |
| tc | out | high when count = N−1 |

Behavior: counts 0…N−1, wraps to 0. `tc` is combinational.

### 4.2 `traffic_light` (Moore FSM)
States: NS_G, NS_Y, RED1, EW_G, EW_Y, RED2 (3-bit encoding).

| State | NS | EW | Duration | Next |
|---|---|---|---|---|
| NS_G | G | R | T_GREEN | NS_Y |
| NS_Y | Y | R | T_YELLOW | RED1 |
| RED1 | R | R | T_ALLRED | EW_G |
| EW_G | R | G | T_GREEN | EW_Y |
| EW_Y | R | Y | T_YELLOW | RED2 |
| RED2 | R | R | T_ALLRED | NS_G |

Transition when `tick && timer == duration−1`; the same signal clears the timer. Reset state is RED2.
Light output encoding `{R,Y,G}`.

### 4.3 `top`
Instantiates the divider (N = CLK_HZ, `tc` = tick) and the FSM.

## 5. Verification
- `tb_modn_counter`: counting sequence, wrap, `tc`, enable hold, clear.
- `tb_top`: scaled-down parameters (CLK_DIV=4, 5/2/1 s). Checks the safety invariant (R1) every clock and that each state lasts exactly duration × CLK_DIV clocks, over 3 full cycles.
- Run: `make test` (Icarus Verilog). Both tests pass.

## 6. Design Decisions & Limitations
- Moore outputs → glitch-free lights.
- Timer reuse of the mod-N counter keeps hardware small; timer width set by longest state.
- Not included: pedestrian button, sensors, flashing-red fault mode (future work).

## 7. Possible Extensions
Pedestrian request input, vehicle-sensor extended green, night-mode flashing yellow.
