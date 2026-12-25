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
      *> GR13 a): a record described as an item of usage national and of
      *> category boolean or numeric-edited "is filled with national
      *> space characters". The files are read as national characters.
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
       01 BB-REC PIC N(4).
       FD BE.
       01 BE-REC PIC N(4).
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
           IF BB-REC (1:2) = N"10"
              AND BB-REC (3:1) = N" " AND BB-REC (4:1) = N" "
               DISPLAY "BOOLEAN NATIONAL SPACES"
           ELSE
               DISPLAY "BOOLEAN WRONG FILL"
           END-IF.
           CLOSE BB.
           OPEN INPUT BE.
           READ BE END-READ.
           IF BE-REC (1:2) = N"10"
              AND BE-REC (3:1) = N" " AND BE-REC (4:1) = N" "
               DISPLAY "EDITED NATIONAL SPACES"
           ELSE
               DISPLAY "EDITED WRONG FILL"
           END-IF.
           CLOSE BE.
           STOP RUN.
