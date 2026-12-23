      *>--- conformance-case
      *> id: GR-14_9_32_4-1
      *> rules: [GR-14.9.32.4-1, 2014-GR-14.9.30.3-2,
      *>    2014-GR-14.9.30.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.32.4 GR1 (RELEASE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "DONE"
           STOP RUN.
       IN-PROC.
           MOVE "CCC" TO SORT-REC
           RELEASE SORT-REC
           MOVE "AAA" TO SORT-REC
           RELEASE SORT-REC
           MOVE "BBB" TO SORT-REC
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SORT-KEY
               END-RETURN
           END-PERFORM.
