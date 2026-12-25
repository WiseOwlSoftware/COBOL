      *>--- conformance-case
      *> id: set-device-mnemonic-85
      *> rules: [1985-SR-VI.6.23.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: set-device-mnemonic-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.3 SR5. The mnemonic-name of the marked SET
      *> statement is associated with a device, not with an external
      *> switch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNOSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DISPLAY-DEVICE IS DEV.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET DEV TO ON
           DISPLAY "DONE".
           STOP RUN.
