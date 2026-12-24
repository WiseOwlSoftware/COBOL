      *>--- conformance-case
      *> id: SR-13_4_6_3-1
      *> rules: [SR-13.4.6.3-1, 2014-SR-13.4.5.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The rule is §2014:13.4.5.2 SR1 at 2014.
      *> §2023:13.4.6.3 SR1 (Sort-merge file description entry). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY  PIC 9.
           05 SORT-NAME PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS LOAD-PARA
               OUTPUT PROCEDURE IS SHOW-PARA
           STOP RUN.
       LOAD-PARA.
           MOVE 3 TO SORT-KEY
           MOVE "GAMMA" TO SORT-NAME
           RELEASE SORT-REC
           MOVE 1 TO SORT-KEY
           MOVE "ALPHA" TO SORT-NAME
           RELEASE SORT-REC
           MOVE 2 TO SORT-KEY
           MOVE "BETA " TO SORT-NAME
           RELEASE SORT-REC.
       SHOW-PARA.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SORT-NAME
               END-RETURN
           END-PERFORM.
