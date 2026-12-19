      *>--- conformance-case
      *> id: 2002-SR-8_4_2_12_2-4
      *> rules: [2002-SR-8.4.2.12.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.12.2 SR4 (Program-address-identifier). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           SET PP TO NULL
           SET PP TO ADDRESS OF PROGRAM "SUBP"
           IF PP = NULL
              DISPLAY "NULL"
           ELSE
              DISPLAY "SET"
           END-IF
           CALL PP USING WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9.
       PROCEDURE DIVISION USING LN.
           ADD 1 TO LN
           DISPLAY "IN SUBP"
           GOBACK.
       END PROGRAM SUBP.
