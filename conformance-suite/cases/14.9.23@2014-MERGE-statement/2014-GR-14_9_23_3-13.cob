      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-13
      *> rules: [2014-GR-14.9.23.3-13, 2014-GR-13.4.5-p1]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.23.3 GR13 (MERGE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFILLG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT U1 ASSIGN TO "DFILLG1.dat".
           SELECT U2 ASSIGN TO "DFILLG2.dat".
           SELECT SM ASSIGN TO "DFILLGs.tmp".
           SELECT GB ASSIGN TO "DFILLGb.dat".
           SELECT GE ASSIGN TO "DFILLGe.dat".
           SELECT BB ASSIGN TO "DFILLGb.dat".
           SELECT BE ASSIGN TO "DFILLGe.dat".
       DATA DIVISION.
       FILE SECTION.
       FD U1.
       01 U1-REC PIC N(2).
       FD U2.
       01 U2-REC PIC N(2).
       SD SM.
       01 SM-REC PIC N(2).
       FD GB.
       01 GB-REC PIC 1(4) USAGE NATIONAL.
       FD GE.
       01 GE-REC PIC ZZZ9 USAGE NATIONAL.
       FD BB.
       01 BB-REC PIC X(8).
       FD BE.
       01 BE-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 O PIC 999.
       01 OE PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT U1.
           MOVE N"10" TO U1-REC. WRITE U1-REC.
           CLOSE U1.
           OPEN OUTPUT U2.
           CLOSE U2.
           MERGE SM ON ASCENDING KEY SM-REC USING U1 U2 GIVING GB.
           MERGE SM ON ASCENDING KEY SM-REC USING U1 U2 GIVING GE.
           OPEN INPUT BB.
           READ BB END-READ.
           DISPLAY "BOOLEAN".
           PERFORM VARYING I FROM 5 BY 1 UNTIL I > 8
               COMPUTE O = FUNCTION ORD(BB-REC(I:1))
               MOVE O TO OE
               DISPLAY OE
           END-PERFORM.
           CLOSE BB.
           OPEN INPUT BE.
           READ BE END-READ.
           DISPLAY "EDITED".
           PERFORM VARYING I FROM 5 BY 1 UNTIL I > 8
               COMPUTE O = FUNCTION ORD(BE-REC(I:1))
               MOVE O TO OE
               DISPLAY OE
           END-PERFORM.
           CLOSE BE.
           STOP RUN.
