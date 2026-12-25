      *>--- conformance-case
      *> id: set-later-mnemonic-name-of-a-device-85
      *> rules: [1985-SR-VI.6.23.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: set-later-mnemonic-name-of-a-device-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.3 SR5: "Mnemonic-name-1 must be associated with
      *> an external switch, the status of which can be altered." The
      *> first mnemonic-name of the marked statement is that of a
      *> switch, the second that of a device. Fails if only the first
      *> one before TO is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW ON STATUS IS SW-ON
           SUITE-DISPLAY-DEVICE IS DEV.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET SW DEV TO ON.
           IF SW-ON DISPLAY "ON" ELSE DISPLAY "OFF".
           STOP RUN.
