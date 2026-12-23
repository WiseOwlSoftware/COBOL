      *>--- conformance-case
      *> id: GR-14_6_3-2
      *> rules: [GR-14.6.3-2, GR-14.6.3-p3, GR-A.2-11,
      *>    2014-GR-14.6.3-p3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.3 GR2 (Execution). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTPROC.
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
           DISPLAY "BEFORE SORT"
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           DISPLAY "AFTER SORT"
           STOP RUN.
       IN-PROC.
           DISPLAY "IN INPUT PROCEDURE"
           MOVE "CCC" TO SORT-REC
           RELEASE SORT-REC
           MOVE "AAA" TO SORT-REC
           RELEASE SORT-REC
           MOVE "BBB" TO SORT-REC
           RELEASE SORT-REC.
       OUT-PROC.
           DISPLAY "IN OUTPUT PROCEDURE"
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SORT-KEY
               END-RETURN
           END-PERFORM.
