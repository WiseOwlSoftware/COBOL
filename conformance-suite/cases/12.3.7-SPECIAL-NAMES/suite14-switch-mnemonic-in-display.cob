      *>--- conformance-case
      *> id: suite14-switch-mnemonic-in-display
      *> rules: [SR-12.3.7.3-5, 2014-SR-12.3.6.2-5, 2002-SR-12.2.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.2 SR5: "Mnemonic-name-1 may be specified only in a
      *> SET statement."
      *> The mnemonic-name of an external switch is written in a
      *> statement other than SET. SWITCH-1 is this implementor's
      *> switch-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W10HC1CV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X UPON SW
           STOP RUN.
