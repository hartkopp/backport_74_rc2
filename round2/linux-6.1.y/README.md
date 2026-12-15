# Runde 2: Patch-Set für linux-6.1.y

> **Stand 15.12.2026:** Sasha Levin hat R3, R4, R5, R7 für diesen Branch selbst zurückportiert (siehe [STATUS.md](../../STATUS.md), Abschnitt "Backports von Sasha Levin"). Unsere Patches dafür werden **nicht** verschickt. Offen ist nur noch **R2** (`1-2caf66eca1bc/`); das wird nach dem Commit von Sashas Patches auf den neuen Stand aufgesetzt, bevor es verschickt wird.

Pro FAILED-Mail ein eigener Thread als Antwort auf diese Mail. Die Patches
hängen nicht voneinander ab (jeder wendet allein auf die Basis an); in
Mainline-Reihenfolge verschicken.

| Thread | antwortet auf FAILED-Mail | Patch | Upstream-Commit | Betreff |
|---|---|---|---|---|
| 1 | `2026121542-conclude-routing-943e@gregkh` | `1-2caf66eca1bc/0001-can-bcm-do-not-remove-the-procfs-entry-in-bcm_notify.patch` | `2caf66eca1bc` | can: bcm: do not remove the procfs entry in bcm_notify() |
| 2 | `2026121503-lusty-tasting-785d@gregkh` | `2-f7c5b6e19684/0001-can-raw-use-a-private-mutex-instead-of-lock_sock.patch` | `f7c5b6e19684` | can: raw: use a private mutex instead of lock_sock() |
| 3 | `2026121541-elude-trump-55b2@gregkh` | `3-c781fc329528/0001-can-isotp-use-a-private-mutex-instead-of-lock_sock.patch` | `c781fc329528` | can: isotp: use a private mutex instead of lock_sock() |
| 4 | `2026121532-moneyless-portly-5319@gregkh` | `4-bcea265a4c04/0001-can-bcm-use-a-private-mutex-instead-of-lock_sock.patch` | `bcea265a4c04` | can: bcm: use a private mutex instead of lock_sock() |
| 5 | `2026121552-unpledged-fang-a975@gregkh` | `5-da0eaf6fd9bb/0001-can-isotp-reject-socket-options-while-a-transfer-is-.patch` | `da0eaf6fd9bb` | can: isotp: reject socket options while a transfer is active |

Die Anpassungen stehen als `[ backport to 6.1: ... ]`-Notiz im Patch.

## Anpassungen (Kurzfassung)

- **`2caf66eca1bc`**: Nur Kontext: `sprintf()` des procfs-Namens samt Kommentar bleibt, die Umstellung auf `snprintf()` kam mit `b98179a6e194` (nicht in stable). Inhaltlich identisch mit Upstream.
- **`f7c5b6e19684`**: Kein `raw_setsockopt_locked()` in diesem Baum: `raw_setsockopt()` nimmt den Lock direkt in den Fällen `CAN_RAW_FILTER`/`CAN_RAW_ERR_FILTER`, dort wird `lock_sock()` durch `ro->conf_lock` ersetzt. Sonst identisch mit Upstream.
- **`c781fc329528`**: Nur Kontext am Ende von `isotp_release()` (kein `sock_prot_inuse_add()`). Inhaltlich identisch mit Upstream.
- **`bcea265a4c04`**: Nur Kontext am Ende von `bcm_release()` (kein `sock_prot_inuse_add()`). Inhaltlich identisch mit Upstream.
- **`da0eaf6fd9bb`**: Kein dynamischer TX-Puffer (`max_pdu_size`) in 6.1: Die Optionen werden vor der `MAX_MSG_LENGTH`-Prüfung gelesen, an derselben Stelle nach Claim und `so->bound`-Nachprüfung. Inhaltlich identisch mit Upstream.

## Basis

`origin/linux-6.1.y` plus die bereits gequeueten CAN-Patches aus der
stable-queue in [`queued/`](queued/):

- `0001-can-bcm-copy-the-CAN-frames-outside-of-lock_sock.patch`
- `0002-can-isotp-always-start-the-rx-timeout-in-ISOTP_WAIT_.patch`

## Vor dem Versenden prüfen

1. Build-Test mit `scripts/build-branch.sh -e -r round2 <linux-stable> 6.1`.
2. Sind die Patches aus `queued/` inzwischen in linux-6.1.y gelandet?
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
  --in-reply-to='2026121542-conclude-routing-943e@gregkh' --thread --no-chain-reply-to \
  round2/linux-6.1.y/1-2caf66eca1bc/*.patch
```

```sh
git send-email --suppress-cc=all --confirm=always \
  --to='stable@vger.kernel.org' \
  --cc='Greg Kroah-Hartman <gregkh@linuxfoundation.org>' \
  --cc='Marc Kleine-Budde <mkl@pengutronix.de>' \
  --cc='Oliver Hartkopp <socketcan@hartkopp.net>' \
  --in-reply-to='2026121503-lusty-tasting-785d@gregkh' --thread --no-chain-reply-to \
  round2/linux-6.1.y/2-f7c5b6e19684/*.patch
```

```sh
git send-email --suppress-cc=all --confirm=always \
  --to='stable@vger.kernel.org' \
  --cc='Greg Kroah-Hartman <gregkh@linuxfoundation.org>' \
  --cc='Marc Kleine-Budde <mkl@pengutronix.de>' \
  --cc='Oliver Hartkopp <socketcan@hartkopp.net>' \
  --in-reply-to='2026121541-elude-trump-55b2@gregkh' --thread --no-chain-reply-to \
  round2/linux-6.1.y/3-c781fc329528/*.patch
```

```sh
git send-email --suppress-cc=all --confirm=always \
  --to='stable@vger.kernel.org' \
  --cc='Greg Kroah-Hartman <gregkh@linuxfoundation.org>' \
  --cc='Marc Kleine-Budde <mkl@pengutronix.de>' \
  --cc='Oliver Hartkopp <socketcan@hartkopp.net>' \
  --in-reply-to='2026121532-moneyless-portly-5319@gregkh' --thread --no-chain-reply-to \
  round2/linux-6.1.y/4-bcea265a4c04/*.patch
```

```sh
git send-email --suppress-cc=all --confirm=always \
  --to='stable@vger.kernel.org' \
  --cc='Greg Kroah-Hartman <gregkh@linuxfoundation.org>' \
  --cc='Marc Kleine-Budde <mkl@pengutronix.de>' \
  --cc='Oliver Hartkopp <socketcan@hartkopp.net>' \
  --in-reply-to='2026121552-unpledged-fang-a975@gregkh' --thread --no-chain-reply-to \
  round2/linux-6.1.y/5-da0eaf6fd9bb/*.patch
```
