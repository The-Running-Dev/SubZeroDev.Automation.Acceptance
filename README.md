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

The current pin stages [r41](https://github.com/The-Running-Dev/SubZeroDev.WindowManager/releases/tag/acceptance-vm-2026-12-21-r41), including a bounded wait for the sign-in input desktop before reading Shift and a fresh tray-icon lookup before the physical right click. It retains native window identity, seventeen shell recovery/power stages, recovery-dialog foreground handoff and independent notification activation. Exact-bundle installer and automation checks run in PowerShell 5.1 and 7; Full execution supplies native qualification. Run it once from the host:

```powershell
gh workflow run windowmanager.yml --repo The-Running-Dev/SubZeroDev.Automation.Acceptance --ref main
gh run list --repo The-Running-Dev/SubZeroDev.Automation.Acceptance --workflow windowmanager.yml --limit 1
gh run watch RUN_ID --repo The-Running-Dev/SubZeroDev.Automation.Acceptance --exit-status
```

The runner restores the `clean` checkpoint and starts `SzaVerify01` even when it is stopped. It runs on Beast's `beast-hyperv` runner; the existing `Win11` VM is not this workflow's fixture. Do not start a second run while the first is using the VM.

Configure `GUEST_ADMIN_USER`, `GUEST_ADMIN_PASSWORD`, `GUEST_STANDARD_USER` and `GUEST_STANDARD_PASSWORD` as repository secrets. Workflows from outside contributors' pull requests need approval every time, because the runner has administrator access to the Hyper-V host.
