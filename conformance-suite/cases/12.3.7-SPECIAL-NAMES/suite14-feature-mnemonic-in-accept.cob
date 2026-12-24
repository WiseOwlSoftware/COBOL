      *>--- conformance-case
      *> id: suite14-feature-mnemonic-in-accept
      *> rules: [SR-12.3.7.3-6, 2014-SR-12.3.6.2-6, 2002-SR-12.2.6.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.2 SR6: "Mnemonic-name-2 may be specified only in
      *> the WRITE statement."
      *> The mnemonic-name of a feature-name is written in ACCEPT. C01
      *> is this implementor's feature-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WBM04HU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-LINE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT X FROM TOP-LINE
           STOP RUN.
