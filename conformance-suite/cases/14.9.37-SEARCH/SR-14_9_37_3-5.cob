      *>--- conformance-case
      *> id: SR-14_9_37_3-5
      *> rules: [SR-14.9.37.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.37.3 SR5 (SEARCH statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-DATA PIC X(5) VALUE "ABCDE".
       01 TBL REDEFINES TBL-DATA.
          05 ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 CNT PIC 99 VALUE 0.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
           SET IX TO 1
           MOVE 10 TO CNT
           SEARCH ELEM VARYING CNT
               AT END DISPLAY "NOT FOUND"
               WHEN ELEM (IX) = "C"
                   MOVE CNT TO CNT-E
                   DISPLAY "FOUND " CNT-E
           END-SEARCH
           STOP RUN.
