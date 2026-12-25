      *>--- conformance-case
      *> id: 2014-GR-14_9_47_3-22
      *> rules: [2014-GR-14.9.47.3-22, 2014-GR-13.18.34.3-1,
      *>    2014-GR-13.18.34.3-8, 2014-GR-14.9.47.3-23]
      *> accept: [2014]
      *> requires: [A.3-37, A.3-37-line, A.3-37-page, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.3 GR22 (WRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AFTPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-CR SYM-LF SYM-FF ARE 14 11 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "aftpg.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT Q ASSIGN TO "aftpg.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT PL ASSIGN TO "aftpl.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT QL ASSIGN TO "aftpl.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD P.
       01 P-REC PIC X(3).
       FD Q.
       01 Q-REC PIC X.
       FD PL LINAGE IS 5 LINES.
       01 PL-REC PIC X(3).
       FD QL.
       01 QL-REC PIC X.
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X.
       01 B PIC X.
       01 WS-LINE PIC X(40).
       01 WS-PTR PIC 99.
       01 WS-CH PIC X.
       01 LC PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT P
           MOVE "AAA" TO P-REC
           WRITE P-REC AFTER ADVANCING 1 LINE
           MOVE "BBB" TO P-REC
           WRITE P-REC AFTER ADVANCING PAGE
           MOVE "CCC" TO P-REC
           WRITE P-REC AFTER ADVANCING 3 LINES
           CLOSE P
           MOVE SPACES TO WS-LINE MOVE 1 TO WS-PTR MOVE "N" TO WS-EOF
           OPEN INPUT Q
           PERFORM UNTIL WS-EOF = "Y"
               READ Q AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE Q-REC TO B PERFORM SHOW
               END-READ
           END-PERFORM
           CLOSE Q
           DISPLAY "NOLINAGE=" WS-LINE
           OPEN OUTPUT PL
           MOVE "AAA" TO PL-REC
           WRITE PL-REC AFTER ADVANCING 1 LINE
           MOVE "BBB" TO PL-REC
           WRITE PL-REC AFTER ADVANCING PAGE
           MOVE LINAGE-COUNTER OF PL TO LC
           DISPLAY "LC=" LC
           CLOSE PL
           MOVE SPACES TO WS-LINE MOVE 1 TO WS-PTR MOVE "N" TO WS-EOF
           OPEN INPUT QL
           PERFORM UNTIL WS-EOF = "Y"
               READ QL AT END MOVE "Y" TO WS-EOF
                   NOT AT END MOVE QL-REC TO B PERFORM SHOW-L
               END-READ
           END-PERFORM
           CLOSE QL
           DISPLAY "LINAGE=" WS-LINE
           STOP RUN.
       SHOW-L.
           IF B NOT = SYM-CR PERFORM SHOW END-IF.
       SHOW.
           EVALUATE B
               WHEN SYM-CR MOVE "<" TO WS-CH
               WHEN SYM-LF MOVE "/" TO WS-CH
               WHEN SYM-FF MOVE "^" TO WS-CH
               WHEN OTHER MOVE B TO WS-CH
           END-EVALUATE
           STRING WS-CH DELIMITED BY SIZE INTO WS-LINE
               WITH POINTER WS-PTR
           END-STRING.
