      *>--- conformance-case
      *> id: set-device-mnemonic-85-control
      *> rules: [1985-SR-VI.6.23.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of set-device-mnemonic-85: mnemonic-name-1 is
      *> associated with an external switch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNOSW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS DEV.
       PROCEDURE DIVISION.
       MAIN-P.
           SET DEV TO ON
           DISPLAY "DONE".
           STOP RUN.
