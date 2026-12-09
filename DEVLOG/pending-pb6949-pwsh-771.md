## PB6949: toolchain bump to pwsh 7.7.1

The pwsh step that PB6948 put off now that winget carries 7.7.1. With the loop stopped and account 1 holding its gates,
the host was upgraded through winget and `toolchain.py bump` moved `toolchain.env` and `scripts/cloud/setup-env.sh`.
The bump also proposed python 3.15.3. winget does not carry it yet, so `PYTHON_VERSION` stays at 3.15.2 and moves in a
later bump. The cloud environment's setup script needs pasting again.
