      *>--- conformance-case
      *> id: suite14_switch_mnemonic_in_set
      *> rules: [SR-12.3.7.3-5, 2014-SR-12.3.6.2-5,
      *>    2002-SR-12.2.6.2-5,
      *>    2002-FMT-8.4.3.1, 2014-FMT-8.4.3.1, 2014-FMT-12.3.6.1,
      *>    2014-GR-12.3.6.3-2, 2002-GR-12.2.6.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR5: "Mnemonic-name-1 may be specified only in
      *> a SET statement." The control of the cases that write it in
      *> another statement: the mnemonic-name of the switch is written
      *> in SET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLSWSET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW TO ON
           IF SW-ON DISPLAY X ELSE DISPLAY "OFF" END-IF
           STOP RUN.
