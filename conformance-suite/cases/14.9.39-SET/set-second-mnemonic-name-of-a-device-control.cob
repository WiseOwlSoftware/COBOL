      *>--- conformance-case
      *> id: set-second-mnemonic-name-of-a-device-control
      *> rules: [SR-14.9.39.3-5, 2014-SR-14.9.35.2-5,
      *>    2002-SR-14.8.35.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-second-mnemonic-name-of-a-device: the list has
      *> the switch alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETMNE2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DISPLAY-DEVICE IS DEV
           SUITE-SWITCH IS SW ON STATUS IS SW-ON.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW TO ON
           IF SW-ON DISPLAY "ON" UPON DEV
           ELSE DISPLAY "OFF" UPON DEV
           END-IF
           STOP RUN.
