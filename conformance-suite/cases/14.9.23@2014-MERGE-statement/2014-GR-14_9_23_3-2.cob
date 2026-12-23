      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-2
      *> rules: [2014-GR-14.9.23.3-2, 2014-GR-14.7.1-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.23.3 GR2 (MERGE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFILLU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT U1 ASSIGN TO "DFILLU1.dat".
           SELECT U2 ASSIGN TO "DFILLU2.dat".
           SELECT SM ASSIGN TO "DFILLUs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD U1.
       01 U1-REC PIC 1(2) USAGE NATIONAL.
       FD U2.
       01 U2-REC PIC Z9 USAGE NATIONAL.
       SD SM.
       01 SM-REC.
          05 SM-K PIC N(2).
          05 SM-T PIC N(2).
       01 SM-X PIC X(8).
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       01 O PIC 999.
       01 OE PIC ZZ9.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT U1.
           MOVE B"10" TO U1-REC. WRITE U1-REC.
           CLOSE U1.
           OPEN OUTPUT U2.
           MOVE 12 TO U2-REC. WRITE U2-REC.
           CLOSE U2.
           MERGE SM ON ASCENDING KEY SM-K USING U1 U2
               OUTPUT PROCEDURE SHOW-R.
           STOP RUN.
       SHOW-R.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SM AT END MOVE "Y" TO EOF-SW
               NOT AT END PERFORM SHOW-TAIL
               END-RETURN
           END-PERFORM.
       SHOW-TAIL.
           DISPLAY "REC".
           PERFORM VARYING I FROM 5 BY 1 UNTIL I > 8
               COMPUTE O = FUNCTION ORD(SM-X(I:1))
               MOVE O TO OE
               DISPLAY OE
           END-PERFORM.
