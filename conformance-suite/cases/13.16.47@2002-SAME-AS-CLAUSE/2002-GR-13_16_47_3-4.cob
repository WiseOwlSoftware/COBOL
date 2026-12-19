      *>--- conformance-case
      *> id: 2002-GR-13_16_47_3-4
      *> rules: [2002-GR-13.16.47.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.47.3 GR4 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR7:
      *> Data-name-1 shall reference an elementary item or a level 1
      *> group item. TMPL is a level 05 group, so SAME AS TMPL is
      *> invalid; DISPLAY LEN shows an unedited numeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEGU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC GROUP-USAGE NATIONAL.
          05 N1 PIC N(2).
          05 N2 PIC N(2).
       01 TGT SAME AS SRC.
       PROCEDURE DIVISION.
           IF FUNCTION LENGTH(TGT) = 4
              DISPLAY "LEN OK"
           ELSE
              DISPLAY "LEN BAD"
           END-IF
           MOVE "AB" TO TGT
           IF N1 OF TGT = N"AB"
              DISPLAY "N1 OK"
           ELSE
              DISPLAY "N1 BAD"
           END-IF
           IF N2 OF TGT = SPACES
              DISPLAY "N2 OK"
           ELSE
              DISPLAY "N2 BAD"
           END-IF
           STOP RUN.
