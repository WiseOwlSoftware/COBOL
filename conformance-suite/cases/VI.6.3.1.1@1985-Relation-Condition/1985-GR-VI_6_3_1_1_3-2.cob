      *>--- conformance-case
      *> id: 1985-GR-VI_6_3_1_1_3-2
      *> rules: [1985-GR-VI.6.3.1.1.3-2]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.1.3 GR2 (Relation Condition). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The index-name stands as the subject and as the object.
      *> WIDE: "The occurrence number that corresponds to the value of
      *> the index-name is compared to the data item or literal." The
      *> elements of TW have four characters, so the third begins at the
      *> ninth position. Fails if a position is compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  NUM PIC 9 VALUE 3.
       01  TW.
           05  EW PIC X(4) OCCURS 5 TIMES INDEXED BY IW.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 3.
           IF IX = 3
               DISPLAY "LIT EQUAL"
           ELSE
               DISPLAY "LIT NOT EQUAL".
           IF IX = NUM
               DISPLAY "ITEM EQUAL"
           ELSE
               DISPLAY "ITEM NOT EQUAL".
           IF IX < 4
               DISPLAY "LESS 4"
           ELSE
               DISPLAY "NOT LESS 4".
           IF IX > 2
               DISPLAY "GREATER 2"
           ELSE
               DISPLAY "NOT GREATER 2".
           IF 3 = IX
               DISPLAY "LIT FIRST EQUAL"
           ELSE
               DISPLAY "LIT FIRST NOT EQUAL".
           IF NUM = IX
               DISPLAY "ITEM FIRST EQUAL"
           ELSE
               DISPLAY "ITEM FIRST NOT EQUAL".
           SET IW TO 3.
           IF IW = 3
               DISPLAY "WIDE LIT EQUAL"
           ELSE
               DISPLAY "WIDE LIT NOT EQUAL".
           IF IW = NUM
               DISPLAY "WIDE ITEM EQUAL"
           ELSE
               DISPLAY "WIDE ITEM NOT EQUAL".
           IF IW < 4
               DISPLAY "WIDE LESS 4"
           ELSE
               DISPLAY "WIDE NOT LESS 4".
           STOP RUN.
