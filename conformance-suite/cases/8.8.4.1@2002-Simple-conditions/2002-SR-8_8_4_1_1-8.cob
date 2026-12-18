      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1-8
      *> rules: [2002-SR-8.8.4.1.1-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1 SR8 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: How does the 2002 text say an index-name compares with
      *> a literal or numeric item, and an index data item with an
      *> index-name: by occurrence number or by raw index value? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY IX JX.
       01  IDX-SAVE USAGE INDEX.
       01  NUM PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3
           SET JX TO 4
           IF IX = 3
               DISPLAY "IX EQ 3"
           ELSE
               DISPLAY "IX NE 3"
           END-IF
           IF IX = NUM
               DISPLAY "IX EQ NUM"
           ELSE
               DISPLAY "IX NE NUM"
           END-IF
           IF IX < JX
               DISPLAY "IX LT JX"
           ELSE
               DISPLAY "IX NOT LT JX"
           END-IF
           SET IDX-SAVE TO IX
           IF IDX-SAVE = IX
               DISPLAY "IDX EQ IX"
           ELSE
               DISPLAY "IDX NE IX"
           END-IF
           IF IDX-SAVE = JX
               DISPLAY "IDX EQ JX"
           ELSE
               DISPLAY "IDX NE JX"
           END-IF
           STOP RUN.
