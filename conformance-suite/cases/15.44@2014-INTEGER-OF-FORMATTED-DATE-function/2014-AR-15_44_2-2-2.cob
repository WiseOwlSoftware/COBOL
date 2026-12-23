      *>--- conformance-case
      *> id: 2014-AR-15_44_2-2-2
      *> rules: [2014-AR-15.44.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.44.2 AR2 (INTEGER-OF-FORMATTED-DATE function). A
      *> refusal: the rule forbids line 8 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1631 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r24 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOFDNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(8) VALUE "19950215".
       01 R PIC 9(7).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION
               INTEGER-OF-FORMATTED-DATE("YYYYMM" A)
           STOP RUN.
