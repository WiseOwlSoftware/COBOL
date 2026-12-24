      *>--- conformance-case
      *> id: suite14-accept-from-undeclared-mnemonic
      *> rules: [SR-14.9.1.3-2, 2014-SR-14.9.1.2-2,
      *>    2002-SR-14.8.1.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_accept_and_display_without_a_mnemonic
      *> source-format: fixed
      *>---
      *> §2014:14.9.1.2 SR2: "Mnemonic-name-1 shall be specified in
      *> the SPECIAL-NAMES paragraph of the environment division". The
      *> FROM phrase names a word that is declared nowhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLACCUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-P.
<<         ACCEPT X FROM NOWHERE
           STOP RUN.
