      *>--- conformance-case
      *> id: GR-12_4_6_4_4-4
      *> rules: [GR-12.4.6.4.4-4, 2014-GR-12.4.6.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.4.4 GR4 (SAME clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SD1 ASSIGN TO "SD1WK".
           SELECT SD2 ASSIGN TO "SD2WK".
           SELECT F1 ASSIGN TO "F1DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "F2DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME SORT AREA FOR SD1 SD2 F1 F2.
       DATA DIVISION.
       FILE SECTION.
       SD  SD1.
       01  S1-REC.
           05 S1-KEY PIC X.
       SD  SD2.
       01  S2-REC.
           05 S2-KEY PIC 9.
       FD  F1.
       01  F1-REC PIC X(4).
       FD  F2.
       01  F2-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X.
       01  IX     PIC 9.
       01  OUT1   PIC X(3).
       01  OUT2   PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2
           MOVE "AAAA" TO F1-REC
           MOVE "BBBB" TO F2-REC
           DISPLAY "F1 " F1-REC
           DISPLAY "F2 " F2-REC
           CLOSE F1 F2
           SORT SD1 ON ASCENDING KEY S1-KEY
               INPUT PROCEDURE IS REL1
               OUTPUT PROCEDURE IS RET1
           DISPLAY OUT1
           SORT SD2 ON DESCENDING KEY S2-KEY
               INPUT PROCEDURE IS REL2
               OUTPUT PROCEDURE IS RET2
           DISPLAY OUT2
           STOP RUN.
       REL1.
           MOVE "C" TO S1-KEY
           RELEASE S1-REC
           MOVE "A" TO S1-KEY
           RELEASE S1-REC
           MOVE "B" TO S1-KEY
           RELEASE S1-REC.
       RET1.
           MOVE SPACES TO OUT1
           MOVE 1 TO IX
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SD1
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE S1-KEY TO OUT1(IX:1)
                       ADD 1 TO IX
               END-RETURN
           END-PERFORM.
       REL2.
           MOVE 2 TO S2-KEY
           RELEASE S2-REC
           MOVE 1 TO S2-KEY
           RELEASE S2-REC
           MOVE 3 TO S2-KEY
           RELEASE S2-REC.
       RET2.
           MOVE SPACES TO OUT2
           MOVE 1 TO IX
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SD2
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE S2-KEY TO OUT2(IX:1)
                       ADD 1 TO IX
               END-RETURN
           END-PERFORM.
