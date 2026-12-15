# Runde 2: Patch-Set für linux-7.3.y

> **Stand 15.12.2026:** Sasha Levin hat R2 für diesen Branch selbst zurückportiert (siehe [STATUS.md](../../STATUS.md), Abschnitt "Backports von Sasha Levin"). Unser Patch wird **nicht** verschickt.

Pro FAILED-Mail ein eigener Thread als Antwort auf diese Mail. Die Patches
hängen nicht voneinander ab (jeder wendet allein auf die Basis an); in
Mainline-Reihenfolge verschicken.

| Thread | antwortet auf FAILED-Mail | Patch | Upstream-Commit | Betreff |
|---|---|---|---|---|
| 1 | `2026121539-epilepsy-shredder-613e@gregkh` | `1-2caf66eca1bc/0001-can-bcm-do-not-remove-the-procfs-entry-in-bcm_notify.patch` | `2caf66eca1bc` | can: bcm: do not remove the procfs entry in bcm_notify() |

Die Anpassungen stehen als `[ backport to 7.3: ... ]`-Notiz im Patch.

## Anpassungen (Kurzfassung)

- **`2caf66eca1bc`**: Nur Kontext: `sprintf()` des procfs-Namens samt Kommentar bleibt, die Umstellung auf `snprintf()` kam mit `b98179a6e194` (nicht in stable). Inhaltlich identisch mit Upstream.

## Basis

`origin/linux-7.3.y` plus die bereits gequeueten CAN-Patches aus der
stable-queue in [`queued/`](queued/):

- `0001-can-bcm-copy-the-CAN-frames-outside-of-lock_sock.patch`
- `0002-can-raw-use-a-private-mutex-instead-of-lock_sock.patch`
- `0003-can-isotp-use-a-private-mutex-instead-of-lock_sock.patch`
- `0004-can-bcm-use-a-private-mutex-instead-of-lock_sock.patch`
- `0005-can-isotp-always-start-the-rx-timeout-in-ISOTP_WAIT_.patch`
- `0006-can-isotp-reject-socket-options-while-a-transfer-is-.patch`

## Vor dem Versenden prüfen

1. Build-Test mit `scripts/build-branch.sh -e -r round2 <linux-stable> 7.3`.
2. Sind die Patches aus `queued/` inzwischen in linux-7.3.y gelandet?
3. Jeder Patch trägt bereits ein abschließendes
   `Signed-off-by: Oliver Hartkopp <socketcan@hartkopp.net>` – bitte gegenlesen.

## Versenden

In dieser Reihenfolge, jeder Aufruf antwortet auf seine FAILED-Mail:

```sh
git send-email --suppress-cc=all --confirm=always \
  --to='stable@vger.kernel.org' \
  --cc='Greg Kroah-Hartman <gregkh@linuxfoundation.org>' \
  --cc='Marc Kleine-Budde <mkl@pengutronix.de>' \
  --cc='Oliver Hartkopp <socketcan@hartkopp.net>' \
  --in-reply-to='2026121539-epilepsy-shredder-613e@gregkh' --thread --no-chain-reply-to \
  round2/linux-7.3.y/1-2caf66eca1bc/*.patch
```
