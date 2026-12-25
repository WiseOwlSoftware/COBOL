      *>--- conformance-case
      *> id: g2002-ordering-name-as-collating-sequence-control
      *> rules: [2002-SR-12.2.6.2-9]
      *> accept: [2002]
      *> requires: [A.3-25]
      *> source-format: fixed
      *>---
      *> The control of g2002-ordering-name-as-collating-sequence:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WJ167K3BK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       SPECIAL-NAMES.
           ORDER TABLE OT IS SUITE-ORDER-TABLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 R PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           STOP RUN.
