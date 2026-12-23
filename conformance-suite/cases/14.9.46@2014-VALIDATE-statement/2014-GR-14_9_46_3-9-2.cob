      *>--- conformance-case
      *> id: 2014-GR-14_9_46_3-9-2
      *> rules: [2014-GR-14.9.46.3-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.46.3 GR9 (VALIDATE statement). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL9098 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VDOVL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OUTER-G.
           05  OV-A PIC X DESTINATION ALT-1.
           05  OV-B PIC X.
       01  R-ALT REDEFINES OUTER-G.
           05  ALT-1 PIC X.
           05  ALT-2 PIC X.
       PROCEDURE DIVISION.
       M1.
           VALIDATE OV-A
           STOP RUN.
