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

Configure `GUEST_ADMIN_USER`, `GUEST_ADMIN_PASSWORD`, `GUEST_STANDARD_USER` and `GUEST_STANDARD_PASSWORD` as repository secrets. Workflows from outside contributors' pull requests need approval every time, because the runner has administrator access to the Hyper-V host.
