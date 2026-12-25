      *>--- conformance-case
      *> id: SR-14_9_34_3-1
      *> rules: [SR-14.9.34.3-1, GR-14.7.2-p1, GR-14.7.1-p1,
      *>    2014-SR-14.9.32.2-1, 2014-GR-14.7.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.34.3 SR1 (RETURN statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC 9.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  SORT-KEY-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           STOP RUN.
       IN-PROC.
           MOVE 3 TO SORT-KEY.
           RELEASE SORT-REC.
           MOVE 1 TO SORT-KEY.
           RELEASE SORT-REC.
           MOVE 2 TO SORT-KEY.
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                       DISPLAY "END"
                   NOT AT END
                       MOVE SORT-KEY TO SORT-KEY-E
                       DISPLAY "KEY " SORT-KEY-E
               END-RETURN
           END-PERFORM.
