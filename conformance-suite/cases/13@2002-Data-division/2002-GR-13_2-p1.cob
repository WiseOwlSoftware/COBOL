      *>--- conformance-case
      *> id: 2002-GR-13_2-p1
      *> rules: [2002-GR-13.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.2 p1 (Data division). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPLATTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-IMPLICIT.
          05 A-NUM PIC 9(3) VALUE 123.
          05 B-ALP PIC X(3) VALUE "ABC".
       01 G-EXPLICIT.
          05 C-NUM PIC 9(3) USAGE DISPLAY VALUE 123.
          05 D-ALP PIC X(3) USAGE DISPLAY VALUE "ABC".
       01 LEN-OUT PIC 99.
       01  LEN-OUT-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY G-IMPLICIT
           MOVE FUNCTION LENGTH(G-IMPLICIT) TO LEN-OUT
           MOVE LEN-OUT TO LEN-OUT-E
           DISPLAY LEN-OUT-E
           IF G-IMPLICIT = G-EXPLICIT
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
