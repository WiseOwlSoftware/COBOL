      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-6-legal
      *> rules: [2002-SR-14.8.36.2-6, SR-14.9.40.3-6,
      *>    2014-SR-14.9.36.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.2 SR6 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability: a nonnumeric SORT key without a STANDARD-1 PROGRAM
      *> COLLATING SEQUENCE reads the native order. SR6e: same byte
      *> positions are taken as key in all records; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK1".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SR-A.
           05 SR-KEY  PIC 9(3).
           05 SR-DATA PIC X(5).
       01  SR-B.
           05 SR-TEXT PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY OF SR-A
               INPUT PROCEDURE IS LOAD-PARA
               OUTPUT PROCEDURE IS SHOW-PARA
           STOP RUN.
       LOAD-PARA.
           MOVE "300alpha" TO SR-TEXT
           RELEASE SR-B
           MOVE "100delta" TO SR-TEXT
           RELEASE SR-B
           MOVE "200bravo" TO SR-TEXT
           RELEASE SR-B.
       SHOW-PARA.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SR-TEXT
               END-RETURN
           END-PERFORM.
