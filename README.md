# t2-suspend-fix

Suspend/resume workaround for an Intel/T2 MacBook using S3/deep sleep, `apple_bce`, `tiny-dfr`, and KDE PowerDevil.

## What it does

The systemd unit runs the script around suspend/resume:

- before suspend:
  - forces `mem_sleep=deep`
  - saves and turns off keyboard/Touch Bar backlights
  - stops PipeWire/WirePlumber so `apple_bce` can unload safely
  - disables HID autoprobe
  - unloads `apple_bce`
- after resume:
  - reloads `apple_bce`
  - probes Touch Bar backlight HID before Touch Bar keyboard HID
  - restores backlight brightness
  - restarts PipeWire/WirePlumber
  - restarts `upower.service` so PowerDevil reopens the recreated keyboard-backlight device

## Files

Package files:

```text
t2-suspend-fix
t2-suspend-fix.service
install.sh
uninstall.sh
```

Installed locations:

```text
/usr/local/sbin/t2-suspend-fix
/etc/systemd/system/t2-suspend-fix.service
```

## Install

```bash
cd ~/t2-suspend-fix
./install.sh
```

The installer enables the service but intentionally does **not** start it immediately, because `ExecStart` is the pre-suspend path.

## Test

Suspend normally from KDE or run:

```bash
systemctl suspend
```

After resume, check:

```bash
systemctl status t2-suspend-fix.service tiny-dfr.service upower.service
journalctl -b -t t2-suspend-fix --no-pager
cat /sys/power/mem_sleep
cat /sys/class/leds/:white:kbd_backlight/brightness
qdbus6 org.kde.Solid.PowerManagement \
  /org/kde/Solid/PowerManagement/Actions/KeyboardBrightnessControl \
  keyboardBrightness
```

The sysfs keyboard brightness and PowerDevil keyboard brightness should match.

## Uninstall

```bash
cd ~/t2-suspend-fix
./uninstall.sh
```

Install/uninstall backups are written to:

```text
/var/backups/t2-suspend-fix/
```
