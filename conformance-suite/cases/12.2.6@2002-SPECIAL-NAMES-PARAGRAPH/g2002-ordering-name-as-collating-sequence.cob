      *>--- conformance-case
      *> id: g2002-ordering-name-as-collating-sequence
      *> rules: [2002-SR-12.2.6.2-9]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2002-ordering-name-as-collating-sequence-control
      *> requires: [A.3-25]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR9 - "Ordering-name-1 may be specified only in
      *> the STANDARD-COMPARE intrinsic function": the PROGRAM COLLATING
      *> SEQUENCE clause names OT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WJ167K3B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         PROGRAM COLLATING SEQUENCE IS OT.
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
