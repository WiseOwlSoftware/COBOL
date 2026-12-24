      *>--- conformance-case
      *> id: suite14-display-upon-undeclared-mnemonic
      *> rules: [SR-14.9.11.3-2, 2014-SR-14.9.10.2-2,
      *>    2002-SR-14.8.10.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_device_mnemonic_in_accept_and_display
      *> source-format: fixed
      *>---
      *> §2014:14.9.10.2 SR2: "Mnemonic-name-1 shall be specified in
      *> the SPECIAL-NAMES paragraph of the environment division". The
      *> UPON phrase names a word that is declared nowhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLDISUN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DEVICE IS DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY X UPON NOWHERE
           STOP RUN.
