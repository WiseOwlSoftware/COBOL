      *>--- conformance-case
      *> id: SR-13_18_38_3-7
      *> rules: [SR-13.18.38.3-7, 2014-SR-13.18.38.2-7,
      *>    2014-FMT-14.9.34.1, FMT-14.9.37.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR7 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXCTX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-DATA PIC X(5) VALUE "ABCDE".
       01  TBL REDEFINES TBL-DATA.
           05  ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 5
               DISPLAY ELEM (IX)
           END-PERFORM
           SET IX TO 3
           IF IX = 3
               DISPLAY "IX IS 3"
           ELSE
               DISPLAY "IX NOT 3"
           END-IF
           DISPLAY ELEM (IX)
           SET IX TO 1
           SEARCH ELEM VARYING IX
               AT END DISPLAY "NOT FOUND"
               WHEN ELEM (IX) = "D"
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY N-E
           END-SEARCH
           STOP RUN.
