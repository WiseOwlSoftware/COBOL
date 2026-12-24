      *>--- conformance-case
      *> id: suite14-ordering-name-as-collating-sequence
      *> rules: [SR-12.3.7.3-9, 2014-SR-12.3.6.2-9, 2002-SR-12.2.6.2-9]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_ordering_name_in_standard_compare
      *> requires: [A.3-25]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR9: "Ordering-name-1 may be specified only in
      *> the STANDARD-COMPARE intrinsic function."
      *> The ordering-name is written as the program collating sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WJ167K3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         PROGRAM COLLATING SEQUENCE IS OT.
       SPECIAL-NAMES.
           ORDER TABLE OT IS "ISO14651_2010_TABLE1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 R PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           STOP RUN.
