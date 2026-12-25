      *>--- conformance-case
      *> id: pb390-set-switch-status-condition-name-control
      *> rules: [SR-14.9.39.3-6, GR-8.4.4.1-p3, 2014-SR-14.9.35.2-6,
      *>    2002-SR-14.8.35.2-6, 1985-SR-VI.6.23.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb390-set-switch-status-condition-name: a switch
      *> status condition-name has no conditional variable; the switch
      *> is set through its mnemonic-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB390SETSR6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW-M ON STATUS IS SW-ON OFF STATUS IS SW-OFF.
       PROCEDURE DIVISION.
       MAIN.
           SET SW-M TO ON.
           IF SW-ON DISPLAY "ON".
           STOP RUN.
