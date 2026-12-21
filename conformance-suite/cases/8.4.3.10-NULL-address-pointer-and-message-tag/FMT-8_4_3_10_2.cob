      *>--- conformance-case
      *> id: FMT-8_4_3_10_2
      *> rules: [FMT-8.4.3.10.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.10.2 (NULL address pointer and message tag
      *> content). An output test: the program must translate and run at
      *> 2023 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the 2023 hand
      *> audit of the API drafts (corrected against the 2023 text,
      *> §2023:8.4.3.10.3 SR1) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NULLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
           SET P1 TO NULL
           IF P1 = NULL
              DISPLAY "P1 NULL"
           ELSE
              DISPLAY "P1 NOT NULL"
           END-IF
           SET P2 TO ADDRESS OF X
           IF P2 = NULL
              DISPLAY "P2 NULL"
           ELSE
              DISPLAY "P2 NOT NULL"
           END-IF
           SET P2 TO NULL
           IF P2 = P1
              DISPLAY "EQUAL"
           ELSE
              DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
