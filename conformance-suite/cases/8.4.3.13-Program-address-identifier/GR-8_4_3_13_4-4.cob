      *>--- conformance-case
      *> id: GR-8_4_3_13_4-4
      *> rules: [GR-8.4.3.13.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.13.4 GR4 (Program-address-identifier). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM "ADDRTEST"
           IF PP = NULL
               DISPLAY "FIRST NULL"
           ELSE
               DISPLAY "FIRST NOT NULL"
           END-IF
           SET PP TO ADDRESS OF PROGRAM "NOSUCHPG"
           IF PP = NULL
               DISPLAY "SECOND NULL"
           ELSE
               DISPLAY "SECOND NOT NULL"
           END-IF
           STOP RUN.
       END PROGRAM ADDRTEST.
