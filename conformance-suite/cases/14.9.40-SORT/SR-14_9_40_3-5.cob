      *>--- conformance-case
      *> id: SR-14_9_40_3-5
      *> rules: [SR-14.9.40.3-5, 2014-GR-14.9.36.3-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR5 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "SRTIN".
           SELECT OUT-FILE ASSIGN TO "SRTOUT".
           SELECT SORT-FILE ASSIGN TO "SRTWK".
       DATA DIVISION.
       FILE SECTION.
       FD IN-FILE.
       01 IN-REC PIC X(10).
       FD OUT-FILE.
       01 OUT-REC PIC X(10).
       SD SORT-FILE.
       01 SORT-REC.
          05 SORT-KEY PIC X(3).
          05 SORT-DATA PIC X(7).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE
           MOVE "BBB2222222" TO IN-REC
           WRITE IN-REC
           MOVE "CCC3333333" TO IN-REC
           WRITE IN-REC
           MOVE "AAA1111111" TO IN-REC
           WRITE IN-REC
           CLOSE IN-FILE
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               USING IN-FILE GIVING OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
