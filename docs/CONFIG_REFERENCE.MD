# Alien configuration reference

`tools/decode_alienconfig_bml.py` recovers the proprietary BML attribute records and resolves `Template_Name` inheritance. The binary format uses an `xml\0` magic, a trailing NUL-terminated string pool, and 16-byte attribute records containing name/value offsets plus control/context fields.

## Core intensity controls

| Parameter | MILD | DEFAULT | MODERATE | MODERATELY_INTENSE | INTENSE |
|---|---:|---:|---:|---:|---:|
| `menace_gauge_seconds_to_fill` | 2 | 3 | 3 | 3 | 4 |
| `menace_cool_down_time` | 30 | 25 | 25 | 20 | 15 |
| `menace_gauge_decrease_time` | 30 | 20 | 20 | 15 | 10 |
| `max_menaces` | 3 | 4 | 4 | 5 | 5 |
| `increase_sweep_duration` | 70 | 50 | 50 | 45 | 40 |
| `Vent_Attract_Time_Min` | 40 | 20 | 35 | 25 | 20 |

The names must not be interpreted independently. For example, the fill value increases in `INTENSE`, while cooldown and decrease time shrink and maximum menace count grows. Runtime code is needed to establish whether “seconds to fill” is literal duration, rate-scale input, or stage duration. The combined profile clearly increases persistence and frequency of pressure.

## Default resolved values

| Parameter | Value |
|---|---:|
| `Vent_Attract_Time_Max` | 20 |
| `Vent_Attract_Time_Min` | 20 |
| `ambush_timeout` | 40 |
| `increase_sweep_duration` | 50 |
| `killtrap_time` | 10 |
| `max_distance` | 10 |
| `max_idle_time` | 5 |
| `max_menaces` | 4 |
| `meance_deemed_time` | 25 |
| `menace_cool_down_time` | 25 |
| `menace_gauge_decrease_time` | 20 |
| `menace_gauge_seconds_to_fill` | 3 |
| `min_distance` | 60 |
| `min_idle_time` | 40 |
| `role_timeout_max` | 45 |
| `role_timeout_min` | 120 |
| `sweep_box_half_width` | 3 |
| `sweep_box_min_half_length` | 16 |

Several apparent min/max pairs are numerically reversed. These may describe directional sweep bounds, random-expression operands, or engine-specific semantics rather than ordinary mathematical minima/maxima. Values are recorded exactly; the labels are not “corrected.”

The complete per-file and inheritance-resolved matrix is in `research/generated/alienconfigs_decoded.csv` and `.json`.
