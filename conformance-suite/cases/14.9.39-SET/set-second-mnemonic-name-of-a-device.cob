      *>--- conformance-case
      *> id: set-second-mnemonic-name-of-a-device
      *> rules: [SR-14.9.39.3-5, 2014-SR-14.9.35.2-5,
      *>    2002-SR-14.8.35.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-second-mnemonic-name-of-a-device-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR5 (§2014:14.9.35.2 SR5, §2002:14.8.35.2
      *> SR5): "Mnemonic-name-1 shall be associated with an external
      *> switch, the status of which may be altered." SW of the marked
      *> statement is associated with a switch, and DEV, the second
      *> mnemonic-name of the list, with a device. Fails if only the
      *> first one is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETMNE2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DISPLAY-DEVICE IS DEV
           SUITE-SWITCH IS SW ON STATUS IS SW-ON.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET SW DEV TO ON
           IF SW-ON DISPLAY "ON" UPON DEV
           ELSE DISPLAY "OFF" UPON DEV
           END-IF
           STOP RUN.
