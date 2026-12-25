      *>--- conformance-case
      *> id: pb454-set-option2-switch-name-control
      *> rules: [SR-14.9.39.3-5, 2014-SR-14.9.35.2-5,
      *>    2002-SR-14.8.35.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb454-set-option2-switch-name: mnemonic-name-1 is
      *> associated with an external switch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB454NEG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DISPLAY-DEVICE IS MY-OUT
           SUITE-SWITCH IS SW-M
           ON STATUS IS SW-ON OFF STATUS IS SW-OFF.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW-M TO ON.
           IF SW-ON DISPLAY "ON" ELSE DISPLAY "OFF" END-IF.
           STOP RUN.
