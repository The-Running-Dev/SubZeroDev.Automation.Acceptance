# SubZeroDev.Automation.Acceptance

A trusted caller for the [SubZeroDev.Automation](https://github.com/The-Running-Dev/SubZeroDev.Automation) reusable Hyper-V acceptance workflow. It proves the GitHub Actions path end to end on the self-hosted `windows-hyperv` runner and the disposable `SzaVerify01` fixture.

Run **VM acceptance** from the Actions tab on `main`:

| Scenario | Expected result |
|---|---|
| `windows-vm.json` | Passes. Both guest accounts read the staged `marker.txt` and capture the desktop |
| `expected-failure.json` | Fails at `missing-file` with an assertion failure, after the staged input check passes |

The `build` job uploads `marker.txt` as the `windows-packages` artifact. The reusable workflow stages it under `artifacts/` and uploads the run evidence, which excludes staged inputs.

Configure `GUEST_ADMIN_USER`, `GUEST_ADMIN_PASSWORD`, `GUEST_STANDARD_USER` and `GUEST_STANDARD_PASSWORD` as repository secrets. Workflows from outside contributors' pull requests need approval every time, because the runner has administrator access to the Hyper-V host.
