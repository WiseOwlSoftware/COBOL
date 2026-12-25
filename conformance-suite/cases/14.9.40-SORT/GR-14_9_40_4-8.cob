      *>--- conformance-case
      *> id: GR-14_9_40_4-8
      *> rules: [GR-14.9.40.4-8, 2014-GR-14.9.36.3-8, GR-14.9.40.4-2,
      *>    2014-GR-14.9.36.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR8 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05  SK1   PIC 9.
           05  SK2   PIC 9.
           05  SNAME PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SK1
                DESCENDING KEY SK2
                INPUT PROCEDURE IS LOAD-PARA
                OUTPUT PROCEDURE IS SHOW-PARA
           STOP RUN.
       LOAD-PARA.
           MOVE "21AAA" TO SORT-REC
           RELEASE SORT-REC
           MOVE "13BBB" TO SORT-REC
           RELEASE SORT-REC
           MOVE "25CCC" TO SORT-REC
           RELEASE SORT-REC
           MOVE "17DDD" TO SORT-REC
           RELEASE SORT-REC
           MOVE "30EEE" TO SORT-REC
           RELEASE SORT-REC.
       SHOW-PARA.
           PERFORM UNTIL WS-EOF = "Y"
              RETURN SORT-FILE
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END DISPLAY SORT-REC
              END-RETURN
           END-PERFORM.
