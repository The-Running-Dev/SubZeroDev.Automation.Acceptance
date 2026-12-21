# SubZeroDev.Automation.Acceptance

A trusted caller for the [SubZeroDev.Automation](https://github.com/The-Running-Dev/SubZeroDev.Automation) reusable Hyper-V acceptance workflow. It proves the GitHub Actions path end to end on the self-hosted `windows-hyperv` runner and the disposable `SzaVerify01` fixture.

Run **VM acceptance** from the Actions tab on `main`:

| Scenario | Expected result |
|---|---|
| `windows-vm.json` | Passes. Both guest accounts read the staged `marker.txt` and capture the desktop |
| `expected-failure.json` | Fails at `missing-file` with an assertion failure, after the staged input check passes |

The `build` job uploads `marker.txt` as the `windows-packages` artifact. The reusable workflow stages it under `artifacts/` and uploads the run evidence, which excludes staged inputs.

## WindowManager

Run **WindowManager VM acceptance** from the Actions tab on `main`. No other step is needed. `windowmanager.json` installs the pinned [SubZeroDev.WindowManager](https://github.com/The-Running-Dev/SubZeroDev.WindowManager) candidate as the standard user, runs the coexistence checks, registers it as the shell, restarts and signs in for the replacement checks, restores Explorer, and restarts once more to prove it. The run fails on any failed check; the evidence holds `acceptance-results` for each step.

WindowManager owns its scenario, guest hook and candidate pins. The build job checks out the immutable commit in `windowmanager-source.json`, stages and verifies its candidate, then validates the staged scenario before requesting the Hyper-V runner. To test another candidate, update that source pin. No commands inside the VM are needed. Per-step `acceptance-summary.json` files retain failed and inconclusive checks; a green orchestration run does not resolve manual acceptance gates.

The current pin stages [r45](https://github.com/The-Running-Dev/SubZeroDev.WindowManager/releases/tag/acceptance-vm-2026-12-21-r45), qualified by successful [Full run 50745693862](https://github.com/The-Running-Dev/SubZeroDev.Automation.Acceptance/actions/runs/50745693862). All seventeen stages passed, including fresh sign-in recovery and independently observed sign-out, restart and shutdown; final cleanup restored Explorer with no replacement host or registration. Raw results remain **123 Pass / 0 Fail / 6 Inconclusive / 6 Skipped**. Separate direct review passes the five appearance images and the one safely ignored unknown-message diagnostic. Four coexistence skips are covered by replacement results; two physical exclusive-fullscreen skips remain. The evidence ZIP is 1,875,535,831 bytes, SHA-256 `b3a6bc0a6af04f887b25a48503a403e22171ef18d366a1f8023152f77b2c8dd4`. See [the qualification ledger](https://github.com/The-Running-Dev/SubZeroDev.WindowManager/blob/fix/heartbeat-dwm-strip-performance/docs/acceptance/NATIVE-VM-2026-12-20.md) for immutable pins and the remaining physical-device/intended-installation coverage. WindowManager PR #93 remains on owner merge hold.

r45 removes only the fixture's tagged native notification after retaining activation evidence, refreshes tray click coordinates after capture, targets the actual running-window button for jump lists, and fixes a reproduced creation/Show race in negative AppID caching. Exact-bundle installer and automation checks passed under PowerShell 5.1 and 7; Full staging and shared-runner validation passed. The historical failed runs below remain unchanged.

The first r41 Full run [50694929718](https://github.com/The-Running-Dev/SubZeroDev.Automation.Acceptance/actions/runs/50694929718) stopped because the reboot input worker received no Hyper-V keyboard. [Shared runner PR #52](https://github.com/The-Running-Dev/SubZeroDev.Automation/pull/52) repairs that temporary absence without counting it as successful input. Both validation and WindowManager execution pin merge `906bfbfabf1100145a46a6b627f87e14d44fd322`. The unchanged r41 retry [50701842087](https://github.com/The-Running-Dev/SubZeroDev.Automation.Acceptance/actions/runs/50701842087) passed ten stages with 115 Pass / 0 Fail / 5 Inconclusive / 6 Skipped observations, then failed fresh held-Shift sign-in: the Guardian returned after 1–6 ms when the input desktop was already active but the fresh key had not arrived. The r42 product preserves immediate held-key escape and waits up to 3.1 seconds for a fresh key, covering the two-second refresh interval plus measured delivery latency. Seven Shift regressions and all 516 core tests pass. Both failed r41 archives remain retained; the later r45 qualification above covers fresh sign-in and power.

[r42 Full run 50711933583](https://github.com/The-Running-Dev/SubZeroDev.Automation.Acceptance/actions/runs/50711933583) passed fifteen stages, including every fresh sign-in check, lock, real sign-out and restart. Shutdown failed before requesting the action: the helper accepted an earlier readiness log for reused PID 2096, before the new panel existed. Its latest cumulative observations are 122 Pass / 1 Fail / 5 Inconclusive / 6 Skipped. The archive is retained and verified. The r43 regression rejects the old helper; PowerShell 5.1 and 7 checks pass.

[r43 Full run 50721527295](https://github.com/The-Running-Dev/SubZeroDev.Automation.Acceptance/actions/runs/50721527295) also failed qualification: 115 Pass / 1 Fail / 5 Inconclusive / 6 Skipped. The tray right-click selected the tooltip above the actual icon; shutdown subsequently hit HRESULT `0x80070002` while querying scheduled tasks. r44 fixes the icon target and removes task deletion during host polling. Both regressions reject the previous scripts and pass in PowerShell 5.1 and 7. The complete archive is retained and verified: 1,595,955,115 bytes, SHA-256 `5a7e7a7c55e2d9e0d72b5e3e28f65e5c93db620013e40badee9f63223b0bdebc`. No failure was waived; the later r45 qualification is recorded above. To repeat the pinned Full run, run once from the host:

```powershell
gh workflow run windowmanager.yml --repo The-Running-Dev/SubZeroDev.Automation.Acceptance --ref main
gh run list --repo The-Running-Dev/SubZeroDev.Automation.Acceptance --workflow windowmanager.yml --limit 1
gh run watch RUN_ID --repo The-Running-Dev/SubZeroDev.Automation.Acceptance --exit-status
```

The runner restores the `clean` checkpoint and starts `SzaVerify01` even when it is stopped. It runs on Beast's `beast-hyperv` runner; the existing `Win11` VM is not this workflow's fixture. Do not start a second run while the first is using the VM.

Configure `GUEST_ADMIN_USER`, `GUEST_ADMIN_PASSWORD`, `GUEST_STANDARD_USER` and `GUEST_STANDARD_PASSWORD` as repository secrets. Workflows from outside contributors' pull requests need approval every time, because the runner has administrator access to the Hyper-V host.
