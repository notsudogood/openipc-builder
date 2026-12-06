################################################################################
#
# devourer
#
################################################################################

# Tracks the fork's master HEAD rather than a fixed SHA, deliberately: the
# drone binary is expected to be built from current mabur + current devourer,
# and this repo is not a release artifact.
#
# The branch name cannot be handed to buildroot directly. Its git backend does
# `git init .` in dl/devourer/git -- which points HEAD at refs/heads/master --
# and then `git fetch origin 'master:master'`, which git refuses ("refusing to
# fetch into branch 'refs/heads/master' checked out at ..."). `master` therefore
# never becomes a local ref and the download aborts with "Commit 'master' does
# not exist in this repository". So resolve the branch to a commit id here and
# hand buildroot a plain SHA, which it handles fine.
#
# This also fixes the old download-cache footgun: buildroot keys dl/ on the
# version STRING, so a literal "master" meant dl/devourer/devourer-master.tar.gz
# was reused forever. A SHA that moves with the branch produces a new tarball.
#
# Feedback-repair build, rollout phase 2: PINNED to notsudogood/devourer branch
# claude/wifi-fpv-link-architecture-1bms9l -- gilankpam/devourer master
# 56eabe4 (what the phase-1 images ran) plus per-packet hardware TX queue
# selection (TxMode::hw_queue), which the turnaround bench drives. The GS image
# built from this branch pins the same commit, so both ends run one radio
# driver.
DEVOURER_SITE = https://github.com/notsudogood/devourer
# 3524f4c (2026-10-20, d11): the batched channel set (FastSetChannel; width
# switches and full-set hops in ~60 USB round trips instead of ~190 on the
# 8822E, parity-proven offline incl. spur channels and 10 MHz), 80 MHz on any
# primary of its block, VHT 1SS rates following the HT power diffs.
# 097c527 (2026-10-21, d12, a data build): LastChannelSetStats -- each
# channel set's time split into lock wait, priming read, write batches,
# single round trips and post-set re-asserts -- and the lean width switch
# (tuning.lean_width, off unless mabur's radio.lean_width).
# b7084d0 (2026-10-24, d15): 097c527 + the 8822E spur table extension to the
# 5880 MHz spike (177@20, 173+177@40), behind tuning.spur_ext_8822e (off
# unless mabur's radio.spur_ext).
# bcf0b86 (2026-10-24, d16): + Gilang's 8822C 40 MHz inject fix (#484):
# DISDATAFB=1 on the CU's 40/80 MHz frames and the wide-TX IGI floor.
# a9a54fe (2026-10-30, d17): bcf0b86 + an 8812EU leaving 10 MHz through a
# full channel set gets its 80M MAC clock and microsecond ticks back (after a
# 10 MHz trip the GS cards read path-B RSSI -110 and SNR ~0 for the rest of
# the flight; that the clock caused it is inferred, not bench-confirmed).
# 925530d (2026-10-31, d18): + IRtlRadio::SetWideTxIgiFloor, the wide-TX
# IGI floor set at runtime (mabur's per-unit learner); the first wide frame
# now arms the floor whatever its value (0 writes nothing).
# 464e8a4 (2026-11-01, d19): + with tuning.spur_ext_8822e (mabur
# radio.spur_ext, off by default), the upper 80 MHz blocks' second spike
# (5800 MHz in 149-161, 5880 in 165-177) gets a CSI-mask weight too, and
# the mask clean covers that entry. Untested on air.
# 3c8a92d (uplink-slot experiment): runtime TBTT hold / EDCA / TX lifetime.
DEVOURER_VERSION = 3c8a92d5cd07e95368d65e7fdb1298df2bc1f951
DEVOURER_SITE_METHOD = git
DEVOURER_LICENSE = GPL-2.0
DEVOURER_LICENSE_FILES = LICENSE

# Source-only. No configure/build/install steps are defined on purpose: the
# tree is consumed by mabur's CMakeLists (add_subdirectory), never built or
# installed standalone. Chip-family selection and the log-level floor are
# passed by mabur.mk, since they are compile-time options of the resulting
# maburd, not of anything this package produces.
DEVOURER_INSTALL_TARGET = NO
DEVOURER_INSTALL_STAGING = NO

$(eval $(generic-package))
