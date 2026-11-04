#!/usr/bin/env python3
"""Display RAM and swap, with combined usage thresholds for Waybar."""

import json
from pathlib import Path


def memory_status(mem):
    # /proc/meminfo reports KiB; match Waybar's GiB display units.
    total = mem["MemTotal"]
    used = total - mem["MemAvailable"]
    swap_used = mem["SwapTotal"] - mem["SwapFree"]
    gib = 1024 ** 2
    percentage = used / total * 100
    state = "normal"
    if percentage > 80:
        state = "critical" if swap_used > 8 * gib else "warning"
    return {
        "text": f"{used / gib:.1f}G/{total / gib:.1f}G   {swap_used / gib:.1f}G  ",
        "class": state,
        "tooltip": f"RAM: {percentage:.1f}%\nSwap: {swap_used / gib:.1f} GiB",
    }


if __name__ == "__main__":
    mem = {
        key: int(value.split()[0])
        for key, value in (
            line.split(":", 1) for line in Path("/proc/meminfo").read_text().splitlines()
        )
    }
    print(json.dumps(memory_status(mem)))
