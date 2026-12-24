      *>--- conformance-case
      *> id: 2014-GR-14_9_46_3-4
      *> rules: [2014-GR-14.9.46.3-4]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.46.3 GR4 (VALIDATE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAGES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RCV    PIC X VALUE "N".
       01  TGT    PIC 9 VALUE 7.
       01  TGT2   PIC 9 VALUE 0.
       01  TGT2-E PIC X.
       01  REC.
           05  Q  PIC X VALUE "Z".
               88  VALUE "Z" INVALID WHEN RCV = "Y".
           05  S  PIC X VALUE "Y" DESTINATION IS RCV.
           05  A  PIC 9 VALUE 5 DESTINATION IS TGT.
           05  B  PIC X DEFAULT TGT DESTINATION IS TGT2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-C SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-CP.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE SPACE TO B
           VALIDATE REC
           MOVE TGT2 TO TGT2-E
           DISPLAY "RCV=" RCV " TGT2=" TGT2-E
           STOP RUN.
