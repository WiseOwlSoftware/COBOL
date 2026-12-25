      *>--- conformance-case
      *> id: set-later-mnemonic-name-of-a-device-85-control
      *> rules: [1985-SR-VI.6.23.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of set-later-mnemonic-name-of-a-device-85: both
      *> mnemonic-names of the statement are that of an external switch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW ON STATUS IS SW-ON
           SUITE-DISPLAY-DEVICE IS DEV.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW SW TO ON.
           IF SW-ON DISPLAY "ON" ELSE DISPLAY "OFF".
           STOP RUN.
