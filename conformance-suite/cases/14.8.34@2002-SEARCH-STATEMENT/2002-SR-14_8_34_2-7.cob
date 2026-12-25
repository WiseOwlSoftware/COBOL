      *>--- conformance-case
      *> id: 2002-SR-14_8_34_2-7
      *> rules: [2002-SR-14.8.34.2-7, 2014-FMT-14.9.34.1,
      *>    2002-FMT-14.8.34.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.34.2 SR7 (SEARCH statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHCN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-AREA.
          05 TBL-VALUES PIC X(9) VALUE "ABCDEFGHI".
       01 TBL REDEFINES TBL-AREA.
          05 ENT OCCURS 3 TIMES ASCENDING KEY IS K1
                INDEXED BY IX.
             10 K1 PIC X.
                88 K1-IS-D VALUE "D".
                88 K1-IS-Z VALUE "Z".
             10 V1 PIC XX.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND D"
               WHEN K1-IS-D (IX)
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND " V1 (IX) " AT " N-E
           END-SEARCH
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND Z"
               WHEN K1-IS-Z (IX)
                   DISPLAY "FOUND Z"
           END-SEARCH
           STOP RUN.
