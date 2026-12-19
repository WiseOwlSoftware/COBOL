      *>--- conformance-case
      *> id: 2002-GR-12_3_4_13_3-1
      *> rules: [2002-GR-12.3.4.13.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.13.3 GR1 (RELATIVE KEY clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> first logical record has a relative record number of 1, and
      *> subsequent logical records have relative record numbers of 2,
      *> 3, 4. The test DISPLAYs WS-KEY, an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELKEY1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELKEY1.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4) VALUE 0.
       01  WS-KEY-ED PIC Z(3)9.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE "ALPHA" TO REL-REC
           WRITE REL-REC
           MOVE WS-KEY TO WS-KEY-ED
           DISPLAY "W " WS-KEY-ED
           MOVE "BRAVO" TO REL-REC
           WRITE REL-REC
           MOVE WS-KEY TO WS-KEY-ED
           DISPLAY "W " WS-KEY-ED
           MOVE "CHARL" TO REL-REC
           WRITE REL-REC
           MOVE WS-KEY TO WS-KEY-ED
           DISPLAY "W " WS-KEY-ED
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 0 TO WS-KEY
           PERFORM UNTIL WS-EOF = "Y"
               READ REL-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE WS-KEY TO WS-KEY-ED
                       DISPLAY "R " WS-KEY-ED " " REL-REC
               END-READ
           END-PERFORM
           CLOSE REL-FILE
           STOP RUN.
