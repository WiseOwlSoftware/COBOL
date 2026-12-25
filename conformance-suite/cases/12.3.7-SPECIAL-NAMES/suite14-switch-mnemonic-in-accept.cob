      *>--- conformance-case
      *> id: suite14-switch-mnemonic-in-accept
      *> rules: [SR-12.3.7.3-5, 2014-SR-12.3.6.2-5, 2002-SR-12.2.6.2-5,
      *>    2002-SR-14.8.1.2-2, 2014-SR-14.9.1.2-2, SR-14.9.1.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_switch_mnemonic_in_set
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR5: "Mnemonic-name-1 may be specified only in a
      *> SET statement."
      *> The mnemonic-name of an external switch is written in a
      *> statement other than SET.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WYKS73C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
<<         ACCEPT X FROM SW
           STOP RUN.
