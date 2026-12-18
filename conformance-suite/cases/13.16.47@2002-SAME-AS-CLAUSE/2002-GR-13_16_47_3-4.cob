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
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEGU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC GROUP-USAGE NATIONAL.
          05 TMPL.
             10 N1 PIC N(2).
             10 N2 PIC N(2).
       01 TGT SAME AS TMPL.
       01 LEN PIC 9(2).
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(TGT) TO LEN
           DISPLAY "LEN " LEN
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
