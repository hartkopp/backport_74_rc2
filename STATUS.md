# Stable-Status der net/can-Patches (Stand: Mails vom 10.11.2026)

Erzeugt aus den 48 Statusmails von Sasha Levin in [`mails/`](mails/)
(`FAILED: patch '...' failed to apply ...` / `Patch '...' has been added ...`).
Zugeordnet wird über den 40-stelligen Upstream-Commit-Hash in jeder Mail,
nicht über den Betreff.

Reihenfolge: wie die Commits auf dem Mainline-Tree liegen (`git log --oneline net/can/`,
älteste zuerst).

Legende: **OK** = "has been added", **FAIL** = "failed to apply",
**–** = keine Mail zu diesem Branch erhalten.

| # | Upstream-Commit | Dateien | Betreff | 5.10 | 5.15 | 6.1 | 6.6 | 6.12 | 6.18 | 7.3 |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `933bf0fcb325` | isotp.c | can: isotp: check the frame type, not just the length | – | – | OK | OK | OK | OK | OK |
| 2 | `962947b69589` | af_can.c, bcm.c, gw.c, isotp.c, raw.c | can: replace ARPHRD_CAN type checks with can_get_ml_priv() | FAIL | FAIL | FAIL | FAIL | FAIL | FAIL | OK |
| 3 | `874f5f14cf62` | isotp.c | can: isotp: check the return values of can_rx_register() in isotp_bind() | OK | OK | OK | OK | OK | OK | OK |
| 4 | `0f3ad9ab40e3` | can-ml.h, netns/can.h, af_can.c, bcm.c, isotp.c, raw.c | can: protect the receive lists with a per-device lock | FAIL | FAIL | FAIL | FAIL | FAIL | FAIL | OK |
| 5 | `43c973a0887d` | isotp.c, raw.c | can: raw, isotp: copy socket options outside of lock_sock() | FAIL | FAIL | FAIL | FAIL | FAIL | FAIL | OK |
| 6 | `12297f855bbd` | proc.c | can: proc: reset pkg_stats atomics individually | OK | OK | OK | OK | OK | OK | OK |
| 7 | `01b19ed9fa03` | proc.c | can: proc: skip stats calculation after reset in can_stat_update() | OK | OK | OK | OK | OK | OK | OK |

Zusätzlich (nicht in der ursprünglichen Liste, aber im Mail-Satz enthalten):

| Upstream-Commit | Dateien | Betreff | 5.10 | 5.15 | 6.1 | 6.6 | 6.12 | 6.18 | 7.3 |
|---|---|---|---|---|---|---|---|---|---|
| `d74307196492` | drivers/net/can/dev/skb.c, can/dev.h, can/skb.h | can: skb: make echo skb freeing safe in any IRQ context | – | – | – | – | – | – | OK |

## Fixes-/Stable-Tags (aus den 7.3-Mails)

| # | Commit | Fixes | Cc: stable |
|---|---|---|---|
| 1 | `933bf0fcb325` | `fb08cba12b52` can: canxl: update CAN infrastructure for CAN XL frames | ja |
| 2 | `962947b69589` | `4e096a18867a` net: introduce CAN specific pointer in the struct net_device | ja |
| 3 | `874f5f14cf62` | `e057dd3fc20f` can: add ISO 15765-2:2016 transport protocol | ja |
| 4 | `0f3ad9ab40e3` | `20bab8b88baa` can: isotp: fix use-after-free race with concurrent NETDEV_UNREGISTER<br>`8e8cda6d737d` can: initial support for network namespaces | ja |
| 5 | `43c973a0887d` | `c18ce101f2e4` [CAN]: Add raw protocol<br>`1e5185c09058` can: raw: add locking for raw flags bitfield | ja, `# depends on "can: protect the receive lists with a per-device lock"` |
| 6 | `12297f855bbd` | `80b5f90158d1` can: statistics: use atomic access in hot path | ja |
| 7 | `01b19ed9fa03` | `80b5f90158d1` can: statistics: use atomic access in hot path | ja |
| – | `d74307196492` | `ae64438be192`, `0ae89beb283a`, `3ccd4c6167d3`, `39549eef3587` | ja (`stable@kernel.org`) |

## Beobachtungen

- **#3, #6, #7** wenden auf allen Branches sauber an. Hier gibt es nichts zu tun.
- **#1** ist ab 6.1 sauber gequeued. Für 5.10/5.15 gibt es keine Mail.
- **#2, #4, #5** scheitern einheitlich auf 5.10 bis 6.18 und laufen nur auf 7.3.
  Sie hängen zusammen: #5 hängt laut Stable-Tag explizit von #4 ab, und #4 baut
  auf dem `can_get_ml_priv()`-Umbau von #2 auf. Gequeued werden müssen sie
  also als Serie #2 → #4 → #5.
- **#4** hat `Fixes: 20bab8b88baa` – das ist der isotp-NETDEV_UNREGISTER-Fix aus
  der `bcm_stable`-Runde. Die Backports von #4 müssen also auf den Stand
  aufsetzen, mit dem `20bab8b88baa` in den jeweiligen Branch gelandet ist.
- Keine der 18 FAILED-Mails nennt "Possible dependencies".
- **`d74307196492`** (drivers/net/can/dev/skb.c) ist bisher nur für 7.3
  gemeldet. Für die älteren Branches gibt es weder OK noch FAIL. Zuständig
  ist Marc Kleine-Budde, nicht Teil dieses Repos.

## Verifikation gegen gregkh/linux (Stand der Branches: 06.11.2026)

Branch-Spitzen: 5.10.274, 5.15.225, 6.1.192, 6.6.162, 6.12.116, 6.18.62.
Die am 10.11. gequeueten Patches sind dort also noch nicht enthalten.

**#1 auf 5.10 und 5.15:** `fb08cba12b52` (CAN XL) ist dort nicht enthalten,
ab 6.1 schon (Teil der Basis). #1 ist für 5.10 und 5.15 also nicht
relevant. Er würde zwar textuell anwenden, braucht aber `can_is_can_skb()`.
Das fehlt in 5.10 und 5.15; in 5.15 gibt es nur `can_is_canfd_skb()`.

**`20bab8b88baa` (Fixes-Ziel von #4)** ist in allen sechs Branches gelandet:

| 5.10 | 5.15 | 6.1 | 6.6 | 6.12 | 6.18 |
|---|---|---|---|---|---|
| `f311bbb29bb0` | `8e018f433559` | `33b9cd9245e2` | `0b811c4bbe3e` | `43884dc7963b` | `7bef39ba76eb` |

**Probelauf der Serie** (`git merge-tree`, Cherry-pick in Mainline-Reihenfolge
auf die Branch-Spitze; bei einem Konflikt wird der Patch übersprungen, wie es
das stable-Tooling auch tut):

| # | Commit | 5.10 | 5.15 | 6.1 | 6.6 | 6.12 | 6.18 |
|---|---|---|---|---|---|---|---|
| 1 | `933bf0fcb325` | (n/a) | (n/a) | OK | OK | OK | OK |
| 2 | `962947b69589` | af_can.c, raw.c | af_can.c | af_can.c | af_can.c | af_can.c | af_can.c |
| 3 | `874f5f14cf62` | OK | OK | OK | OK | OK | OK |
| 4 | `0f3ad9ab40e3` | af_can.c, isotp.c, raw.c | af_can.c, isotp.c, raw.c | af_can.c, isotp.c, raw.c | af_can.c, isotp.c, raw.c | af_can.c, isotp.c, raw.c | af_can.c, isotp.c |
| 5 | `43c973a0887d` | raw.c | raw.c | raw.c | raw.c | raw.c | raw.c |
| 6 | `12297f855bbd` | OK | OK | OK | OK | OK | OK |
| 7 | `01b19ed9fa03` | OK | OK | OK | OK | OK | OK |

Damit sind die Mails reproduziert. Die Konflikte bei #4 und #5 sind teilweise
Folgekonflikte, weil im Probelauf #2 (bzw. #4) fehlt. Das tatsächliche
Konfliktbild ergibt sich erst, wenn #2 je Branch zurückportiert ist.

## Backport-Status

Die Serie #2 → #4 → #5 ist für alle sechs Branches erstellt und baut mit den
Minimal-Configs aus `configs/` nach jedem einzelnen Patch fehler- und
warnungsfrei (`scripts/build-all.sh -e`), siehe
`linux-X.Y.y/`. Die Anpassungen stehen als `[ backport to X.Y: ... ]`-Notiz in den
Commit-Messages und als Kurzfassung in `linux-X.Y.y/README.md`.

| | 5.10 | 5.15 | 6.1 | 6.6 | 6.12 | 6.18 |
|---|---|---|---|---|---|---|
| Voraussetzungen | `ee8b94c8510c`, `11c9027c983e`, `c275a176e4b6` | – | – | – | – | – |
| #2 `962947b69589` | angepasst | angepasst | angepasst | angepasst | angepasst | angepasst |
| #4 `0f3ad9ab40e3` | angepasst | angepasst | angepasst | angepasst | angepasst | nur Kontext |
| #5 `43c973a0887d` | angepasst | angepasst | angepasst | angepasst | angepasst | angepasst |
| Patches im Set | 6 | 3 | 3 | 3 | 3 | 3 |
| Build-Test | OK (`-e`) | OK (`-e`) | OK (`-e`) | OK (`-e`) | OK (`-e`) | OK (`-e`) |

Wichtigste strukturelle Unterschiede zu Mainline:

- **#2**: Die stable-Bäume haben kein `can_skb_ext`. `raw.c` braucht überall
  zusätzlich `#include <linux/can/can-ml.h>` (upstream mit `faba5860fcf9`).
- **#4**: `raw_setsockopt_locked()` (aus `1e5185c09058`) gibt es nur in 6.18.
  Davor wird RTNL direkt in `raw_setsockopt()` entfernt. Bis 6.12 hält
  `so->dev` und bis 5.15 auch `ro->dev` eine ungetrackte Referenz
  (`dev_hold()`). In 5.10/5.15 ist `dev->reg_state` ein Bitfeld und wird
  ohne `READ_ONCE()` gelesen.
- **#5**: Überall nutzt `raw_getsockopt()` noch `copy_to_user()`/`put_user()`
  statt `getsockopt_iter`. Die Kopie und das `put_user()` bei `-ERANGE`
  wandern hinter `release_sock()`. Bis 6.12 kopiert `raw_setsockopt()` schon
  vor `lock_sock()`, dort entfällt der setsockopt-Teil. 5.10 kennt kein
  `-ERANGE` beim Filter-Auslesen; dieses Verhalten bleibt erhalten.
- **5.10**: `ro->dev` kam mit `ee8b94c8510c` ("can: raw: fix receiver memory
  leak", 2023), der dort samt zwei Folgefixes nie gelandet ist. Die drei
  Commits laufen als Voraussetzung vor der Serie mit.

---

# Runde 2: Stable-Status der Folgepatches aus 7.4-rc (Mails vom 15.12.2026)

Erzeugt aus den 37 Statusmails von Greg Kroah-Hartman in
[`mails/2026-12/`](mails/2026-12/), zugeordnet über den Upstream-Hash in
der Mail. Reihenfolge nach Author-Datum (die sieben `net/can`-Patches sind
eine Serie mit fortlaufenden Zeitstempeln; die Mainline-Reihenfolge wird
noch gegen gregkh/linux geprüft).

Legende: **OK** = "has been added", **FAIL** = "failed to apply",
**–** = keine Mail.

| # | Upstream-Commit | Datei | Betreff | 5.10 | 5.15 | 6.1 | 6.6 | 6.12 | 6.18 | 7.3 |
|---|---|---|---|---|---|---|---|---|---|---|
| R1 | `a2bdc43c05f9` | bcm.c | can: bcm: copy the CAN frames outside of lock_sock() | – | – | OK | OK | OK | OK | OK |
| R2 | `2caf66eca1bc` | bcm.c | can: bcm: do not remove the procfs entry in bcm_notify() | – | – | FAIL | FAIL | FAIL | FAIL | FAIL |
| R3 | `f7c5b6e19684` | raw.c | can: raw: use a private mutex instead of lock_sock() | – | – | FAIL | FAIL | FAIL | OK | OK |
| R4 | `c781fc329528` | isotp.c | can: isotp: use a private mutex instead of lock_sock() | – | – | FAIL | FAIL | FAIL | OK | OK |
| R5 | `bcea265a4c04` | bcm.c | can: bcm: use a private mutex instead of lock_sock() | – | – | FAIL | FAIL | FAIL | OK | OK |
| R6 | `4b558c0ccb62` | isotp.c | can: isotp: always start the rx timeout in ISOTP_WAIT_DATA state | – | – | OK | OK | OK | OK | OK |
| R7 | `da0eaf6fd9bb` | isotp.c | can: isotp: reject socket options while a transfer is active | – | – | FAIL | OK | OK | OK | OK |

Zusätzlich im Mail-Satz, nicht von dir (Autor: Zhu Ling, `drivers/net/can/dev/netlink.c`):

| Upstream-Commit | Betreff | 6.18 | 7.3 |
|---|---|---|---|
| `36da93199869` | can: netlink: fix static FD-NON-ISO mode validation | FAIL | OK |

## Fixes-/Stable-Tags

| # | Fixes | Cc: stable |
|---|---|---|
| R1 | `ffd980f976e7` [CAN]: Add broadcast manager (bcm) protocol | ja |
| R2 | `76fe372ccb81` can: bcm: Remove proc entry when dev is unregistered. | ja |
| R3 | `c18ce101f2e4` [CAN]: Add raw protocol | ja, `# depends on "can: raw, isotp: copy socket options outside of lock_sock()"` |
| R4 | `e057dd3fc20f` can: add ISO 15765-2:2016 transport protocol | ja, `# depends on "can: raw, isotp: copy socket options outside of lock_sock()"` |
| R5 | `ffd980f976e7` [CAN]: Add broadcast manager (bcm) protocol | ja, `# depends on "can: bcm: copy the CAN frames outside of lock_sock()"` |
| R6 | `e057dd3fc20f` can: add ISO 15765-2:2016 transport protocol | ja |
| R7 | `e057dd3fc20f` can: add ISO 15765-2:2016 transport protocol | ja |

## Beobachtungen

- **5.10 und 5.15: keine Mails**, weil beide Branches seit Anfang Dezember
  2026 EOL sind. Runde 2 betrifft damit nur 6.1, 6.6, 6.12, 6.18 (und 7.3).
- **R1 und R6** laufen auf allen gemeldeten Branches sauber durch.
- **R3, R4, R5** (private mutex) scheitern einheitlich auf 6.1 bis 6.12 und
  laufen ab 6.18. Runde 1 ist überall released (siehe unten), die Ursache
  ist also struktureller Natur und muss pro Branch analysiert werden.
- **R2** scheitert überall, **auch auf 7.3**: Der Kontext in `bcm_connect()`
  stammt aus `b98179a6e194` ("can: proc: remove pointers from CAN specific
  proc output", 7.4-rc ohne stable-Tag), das in keinem stable-Branch ist
  (`snprintf()` statt `sprintf()` beim procfs-Namen).
- **R7** scheitert nur auf 6.1.
- Keine der 16 FAILED-Mails nennt "Possible dependencies" (Feld leer).

## Abgleich mit stable-queue und gregkh/linux (Stand 15.12.2026)

Branch-Spitzen: 6.1.195, 6.6.165, 6.12.122, 6.18.68, 7.3.9;
stable-queue `70ab45318613` (15.12.2026).

| Patch | 6.1 | 6.6 | 6.12 | 6.18 | 7.3 |
|---|---|---|---|---|---|
| Runde 1 #2 `962947b69589` | 6.1.193 | 6.6.163 | 6.12.118 | 6.18.64 | 7.3.5 |
| Runde 1 #4 `0f3ad9ab40e3` | 6.1.193 | 6.6.163 | 6.12.118 | 6.18.64 | 7.3.5 |
| Runde 1 #5 `43c973a0887d` | 6.1.193 | 6.6.163 | 6.12.118 | 6.18.64 | 7.3.5 |
| R1 `a2bdc43c05f9` | queued | queued | queued | queued | queued |
| R2 `2caf66eca1bc` | – | – | – | – | – |
| R3 `f7c5b6e19684` | – | – | – | queued | queued |
| R4 `c781fc329528` | – | – | – | queued | queued |
| R5 `bcea265a4c04` | – | – | – | queued | queued |
| R6 `4b558c0ccb62` | queued | queued | queued | queued | queued |
| R7 `da0eaf6fd9bb` | – | queued | queued | queued | queued |

**Probelauf** (`git merge-tree`, Basis = Branch-Spitze + die gequeueten
CAN-Patches aus der stable-queue, fehlende Patches in Mainline-Reihenfolge,
Konflikt = übersprungen):

| Patch | 6.1 | 6.6 | 6.12 | 6.18 | 7.3 |
|---|---|---|---|---|---|
| R2 `2caf66eca1bc` | bcm.c | bcm.c | bcm.c | bcm.c | bcm.c |
| R3 `f7c5b6e19684` | raw.c | raw.c | raw.c | (queued) | (queued) |
| R4 `c781fc329528` | isotp.c | isotp.c | isotp.c | (queued) | (queued) |
| R5 `bcea265a4c04` | bcm.c | bcm.c | bcm.c | (queued) | (queued) |
| R7 `da0eaf6fd9bb` | isotp.c | (queued) | (queued) | (queued) | (queued) |

Damit sind alle 16 FAILED-Mails reproduziert.

## Backport-Status Runde 2

Patches in [`round2/linux-X.Y.y/`](round2/), ein Verzeichnis pro
FAILED-Mail. `b98179a6e194` wird **nicht** mitgenommen (Feature mit
bewusster proc-ABI-Änderung, ohne stable-Tag, wendet auf 6.1–6.18 selbst
nicht sauber an); R2 wird stattdessen auf den `sprintf()`-Kontext angepasst.

| Patch | 6.1 | 6.6 | 6.12 | 6.18 | 7.3 |
|---|---|---|---|---|---|
| R2 `2caf66eca1bc` | Kontext | Kontext | Kontext | Kontext | Kontext |
| R3 `f7c5b6e19684` | angepasst | angepasst | angepasst | (queued) | (queued) |
| R4 `c781fc329528` | Kontext | Kontext | Kontext | (queued) | (queued) |
| R5 `bcea265a4c04` | Kontext | Kontext | Kontext | (queued) | (queued) |
| R7 `da0eaf6fd9bb` | Kontext | (queued) | (queued) | (queued) | (queued) |
| Patches im Set | 5 | 4 | 4 | 1 | 1 |
| Build-Test | OK (`-e`) | OK (`-e`) | OK (`-e`, INET) | OK (`-e`, INET) | OK (`-e`) |

"Kontext" = nur der Kontext ist angepasst, die Änderung ist inhaltlich
identisch mit Upstream (per `scripts/diffdiff.py`, siehe
[`VERIFY.md`](VERIFY.md)). "angepasst" = R3 ersetzt `lock_sock()` in
`raw_setsockopt()` direkt in den Fällen `CAN_RAW_FILTER`/`CAN_RAW_ERR_FILTER`,
da es dort kein `raw_setsockopt_locked()` gibt. Jeder Patch wendet allein
auf Spitze + Queue an; es gibt keine Abhängigkeiten zwischen den Threads.

**Build-Test Runde 2:** Alle fünf Branches bauen nach jedem einzelnen Patch
fehler- und warnungsfrei (`scripts/build-all.sh -e -r round2`). Für 6.12 und
6.18 braucht die Minimal-Config seit 6.12.122/6.18.68 `CONFIG_INET=y`: Der
stable-Backport von `22c1264415ef` ("tcp: move __reqsk_free() out of line",
Stable-dep-of `2b9fd1a0abf0`) verschiebt `__reqsk_free()` nach
`net/ipv4/inet_connection_sock.c`, während `net/core/request_sock.o` dort
weiterhin bedingungslos gebaut wird. Ohne `CONFIG_INET` schlägt deshalb schon
die unveränderte Branch-Spitze beim Linken fehl (`undefined reference to
__reqsk_free`); das hat nichts mit den CAN-Patches zu tun. Die Configs wurden
mit `scripts/refresh-configs.sh` auf die aktuellen Stände gebracht, für 6.12
und 6.18 mit `-e INET`.

## Backports von Sasha Levin (Mails vom 15.12.2026)

Sasha hat Runde 2 weitgehend selbst zurückportiert, jeweils als Antwort auf
Gregs FAILED-Mail (Mails in [`mails/2026-12-SashaLevin/`](mails/2026-12-SashaLevin/)).
Beim Abgleich mit der stable-queue (Stand `0927dffdfb`, 15.12.2026 18:49)
war noch keiner davon gequeuet.

| Branch | Upstream | Patch | Message-ID | Sashas Notiz |
|---|---|---|---|---|
| 6.1 | `c781fc329528` | can: isotp: use a private mutex instead of lock_sock() | `20261215184116.1409613-1-sashal@kernel.org` | Adjusted context in isotp_release() due to the missing sock_prot_inuse_add() call. |
| 6.1 | `f7c5b6e19684` | can: raw: use a private mutex instead of lock_sock() | `20261215184952.1478615-1-sashal@kernel.org` | Applied conf_lock separately in the filter and error mask cases because raw_setsockopt_locked() is absent. |
| 6.1 | `bcea265a4c04` | can: bcm: use a private mutex instead of lock_sock() | `20261215185035.1480825-1-sashal@kernel.org` | Removed the outdated lock_sock() reference from the bcm_notify() comment. |
| 6.1 | `da0eaf6fd9bb` | can: isotp: reject socket options while a transfer is active | `20261215185409.1484480-1-sashal@kernel.org` | Placed the socket option reads before the MAX_MSG_LENGTH check instead of dynamic buffer allocation. |
| 6.6 | `c781fc329528` | can: isotp: use a private mutex instead of lock_sock() | `20261215183812.1383136-1-sashal@kernel.org` | Adjusted context for the older isotp_bind() signature and missing sock_prot_inuse_add() call in isotp_release(). |
| 6.6 | `f7c5b6e19684` | can: raw: use a private mutex instead of lock_sock() | `20261215184702.1471538-1-sashal@kernel.org` | adapted locking to individual filter cases in raw_setsockopt() because raw_setsockopt_locked() is absent |
| 6.6 | `bcea265a4c04` | can: bcm: use a private mutex instead of lock_sock() | `20261215184752.1473437-1-sashal@kernel.org` | Shortened the comment in bcm_notify() to remove the obsolete claim that lock_sock() protects bo->ifindex. |
| 6.12 | `c781fc329528` | can: isotp: use a private mutex instead of lock_sock() | `20261215183518.1358330-1-sashal@kernel.org` | Adjusted context in isotp_release() for the missing sock_prot_inuse_add() call. |
| 6.12 | `f7c5b6e19684` | can: raw: use a private mutex instead of lock_sock() | `20261215184425.1422875-1-sashal@kernel.org` | Applied locking changes directly in raw_setsockopt() because raw_setsockopt_locked() is absent. |
| 6.12 | `bcea265a4c04` | can: bcm: use a private mutex instead of lock_sock() | `20261215184507.1432655-1-sashal@kernel.org` | Omitted the sock_prot_inuse_add() decrement in bcm_release() because the matching increment is absent. |
| 6.18 | `2caf66eca1bc` | can: bcm: do not remove the procfs entry in bcm_notify() | `20261215185529.1507899-1-sashal@kernel.org` | Kept the existing sprintf() with %lu to match the return type of sock_i_ino(). |
| 7.3 | `b98179a6e194` | can: proc: remove pointers from CAN specific proc output | `20261215185130.1474666-1-sashal@kernel.org` | Stable-dep-of: 2caf66eca1bc |
| 7.3 | `2caf66eca1bc` | can: bcm: do not remove the procfs entry in bcm_notify() | `20261215185130.1474666-2-sashal@kernel.org` | – |

### Abdeckung

| Patch | 6.1 | 6.6 | 6.12 | 6.18 | 7.3 |
|---|---|---|---|---|---|
| R2 `2caf66eca1bc` | **offen** | **offen** | **offen** | Sasha | Sasha (+ `b98179a6e194`) |
| R3 `f7c5b6e19684` | Sasha | Sasha | Sasha | (queued) | (queued) |
| R4 `c781fc329528` | Sasha | Sasha | Sasha | (queued) | (queued) |
| R5 `bcea265a4c04` | Sasha | Sasha | Sasha | (queued) | (queued) |
| R7 `da0eaf6fd9bb` | Sasha | (queued) | (queued) | (queued) | (queued) |

### Vergleich mit unseren Backports in `round2/`

Verglichen wurden die Änderungszeilen (+/−) von Sashas Patches mit unseren
Commits:

- **R4** (6.1/6.6/6.12), **R7** (6.1), **R2** (6.18/7.3): **identisch**. Sasha
  hat dieselben Anpassungen gewählt (`sock_prot_inuse_add()` fehlt, Optionen
  vor `MAX_MSG_LENGTH` lesen, `sprintf()` mit `%lu`).
- **R3** (6.1/6.6/6.12): gleicher Code, ebenfalls `conf_lock` direkt in den
  Fällen `CAN_RAW_FILTER`/`CAN_RAW_ERR_FILTER` von `raw_setsockopt()`.
  Abweichend nur Kommentare: Struct-Kommentar "protects bind, filters and
  err_mask" (bei uns wie upstream "… and setsockopt"), zusätzlich der
  upstream-Kommentar zum Kopieren vor dem Lock am Anfang von
  `raw_setsockopt()`.
- **R5** (6.1/6.6/6.12): gleicher Code, zusätzlich korrigiert Sasha den
  `bcm_notify()`-Kommentar, nach dem `bo->ifindex` durch `lock_sock()`
  geschützt sei. Bei uns erledigt das R2, das vor R5 liegt; Sasha hat R2 auf
  diesen Branches nicht.
- **7.3**: Sasha legt `b98179a6e194` ("can: proc: remove pointers from CAN
  specific proc output") als `Stable-dep-of` vor R2, die Variante, die wir
  verworfen hatten. Auf 7.3 wendet sie unverändert an, R2 ist dann
  unverändert; das Ergebnis ist gleichwertig.

Inhaltlich decken Sashas Patches damit alles ab, was wir für diese
Branch/Patch-Kombinationen vorbereitet hatten. Unsere entsprechenden
Patches in `round2/` werden **nicht** verschickt.

### Offen

1. **R2 `2caf66eca1bc` für 6.1, 6.6 und 6.12**: Die FAILED-Mails dazu
   (`2026121542-conclude-routing-943e@gregkh`,
   `2026121541-margin-gravity-cd49@gregkh`,
   `2026121541-buffer-jawline-96d2@gregkh`) sind noch unbeantwortet.
   Möglicherweise kümmert sich Sasha auch darum.
2. **Abwarten**, was Greg aus Sashas Patches übernimmt (stable-queue bzw.
   Releases) und ob Sasha R2 für 6.1/6.6/6.12 nachliefert.
3. Falls R2 danach noch fehlt: unser R2 für 6.1/6.6/6.12 auf den dann
   committeten Stand (Spitze + Queue inkl. Sashas Patches) neu aufsetzen.
   Unser jetziger R2 setzt auf dem Stand *vor* den Mutex-Patches auf und
   konfliktet mit Sashas R5 in `bcm_notify()`. Der Konflikt ist trivial
   (Probelauf): Die Kommentaränderung ist in Sashas R5 schon enthalten,
   übrig bleibt nur das Entfernen des procfs-Blocks in `bcm_notify()`.
   Danach Build-Test mit `-e` und Versand als Antwort auf die drei
   FAILED-Mails oben.

## Stand 18.12.2026 (neue Mails von Greg, stable-queue `95259355f2` vom 17.12.)

Ausgewertet: [`mails/2026-12-16-GregsLatest/`](mails/2026-12-16-GregsLatest/)
(Status- und stable-rc-Review-Mails) und die nachgereichte Sasha-Mail zum
netlink-Patch. "review" = in Gregs stable-rc-Reviewserie, also auf dem Weg
in das nächste Release.

| Patch | 6.1 | 6.6 | 6.12 | 6.18 | 7.3 |
|---|---|---|---|---|---|
| R1 bcm copy frames `a2bdc43c05f9` | review | review | review | review | review |
| R2 bcm procfs `2caf66eca1bc` | **offen** | **offen** | **offen** | review (Sasha) | review (Sasha, + `b98179a6e194`) |
| R3 raw mutex `f7c5b6e19684` | Sasha gesendet | Sasha gesendet | Sasha gesendet | review | review |
| R4 isotp mutex `c781fc329528` | Sasha gesendet | Sasha gesendet | Sasha gesendet | review | review |
| R5 bcm mutex `bcea265a4c04` | Sasha gesendet | Sasha gesendet | Sasha gesendet | review | review |
| R6 isotp rx timeout `4b558c0ccb62` | review | review | review | review | review |
| R7 isotp sockopt `da0eaf6fd9bb` | Sasha gesendet | review | review | review | review |
| netlink FD-NON-ISO `36da93199869` | n/a | n/a | n/a | review (Sasha) | review |

"Sasha gesendet" = Sashas Backport vom 15.12. abends liegt vor, ist aber
weder "added" noch in der stable-queue. Seine Backports für 6.18/7.3 hat
Greg dagegen am 16.12. übernommen.

### netlink-Patch (CAN-Driver-Layer)

`36da93199869` ("can: netlink: fix static FD-NON-ISO mode validation",
`drivers/net/can/dev/netlink.c`) korrigiert `6742ca18cb41` ("can: netlink:
add userland error messages"), das erst seit v6.18-rc1 existiert. Für 6.1
bis 6.12 ist der Patch damit **nicht relevant** (keine Mails, korrekt).
6.18: FAILED, Sasha hat zurückportiert ([ sashal: Declared and initialized
deactivated because the CAN XL changes that introduced it are absent. ]).
Geprüft: `deactivated = ~cm->flags & cm->mask` entspricht exakt der
Mainline-Definition (eingeführt mit `233134af208`, "can: netlink: add
CAN_CTRLMODE_XL_TMS flag") an derselben Stelle; der Rest ist identisch mit
Upstream. 7.3 wendete direkt an. Beide sind in der Reviewserie.

### Sonstiges in Gregs Reviewserien

- `can: flexcan: Fix probing for m68k_coldfire` (6.12, 6.18, 7.3): Treiber,
  nicht Teil dieser Arbeit.
- `bonding: reject IEEE 802.15.4 and 6LoWPAN devices in bond_enslave`: kein
  CAN.

### Bewertung und nächste Schritte

- **6.18 und 7.3 sind vollständig** (alle Patches in der Reviewserie).
- **6.1, 6.6, 6.12**: R3, R4, R5 (und R7 für 6.1) hängen an Sashas
  Backports, die Greg noch nicht übernommen hat. **R2** hat weiterhin
  niemand geliefert.
- Vorgehen: weiter abwarten, ob Greg Sashas Backports für 6.1–6.12
  übernimmt und ob Sasha R2 nachliefert. Danach R2 für 6.1/6.6/6.12 auf den
  committeten Stand aufsetzen (siehe "Offen" oben). Werden Sashas Backports
  für 6.1–6.12 in absehbarer Zeit nicht übernommen, wäre eine kurze
  Nachfrage auf stable@ sinnvoll; unsere inhaltlich gleichwertigen Patches
  in `round2/` stünden als Ersatz bereit.
