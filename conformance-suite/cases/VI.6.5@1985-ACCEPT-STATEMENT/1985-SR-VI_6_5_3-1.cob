      *>--- conformance-case
      *> id: 1985-SR-VI_6_5_3-1
      *> rules: [1985-SR-VI.6.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_5_3-1-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.5.3 SR1: "Mnemonic-name-1 in format 1 must also be
      *> specified in the SPECIAL-NAMES paragraph of the Environment
      *> Division and must be associated with a hardware device." NODEV
      *> is not specified in the SPECIAL-NAMES paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBVF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-ACCEPT-DEVICE IS DEV
           SUITE-SWITCH IS SW-M ON STATUS IS SW-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       P2.
<<         ACCEPT X FROM NODEV.
