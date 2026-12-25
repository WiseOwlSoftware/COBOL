      *>--- conformance-case
      *> id: SR-8_5_3_2-p2
      *> rules: [SR-8.5.3.2-p2, GR-8.5.3.1-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.2 (Types). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2023 new-04 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.5.3.2: a weakly-typed item is used like an untyped
      *> item: redefined, renamed, reference-modified, moved to
      *> and from, and passed to an untyped group formal.
      *> Fails if a weakly-typed item is refused where an untyped item
      *> of its description is accepted, or gives another value there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D532W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WK-T TYPEDEF.
          05 WA PIC X(3).
          05 WN PIC 9(3).
       01 W TYPE WK-T.
       01 V REDEFINES W PIC X(6).
       01 R.
          05 W2 TYPE WK-T.
          05 W3 PIC X(2).
       66 RN RENAMES W2 THRU W3.
       01 U.
          05 UA PIC X(3).
          05 UN PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC123" TO W
           DISPLAY V
           DISPLAY W (2:3)
           MOVE W TO U
           DISPLAY UA
           MOVE SPACES TO R
           MOVE U TO W2
           MOVE "ZZ" TO W3
           DISPLAY RN
           IF W = U DISPLAY "EQ" END-IF
           IF W IS NOT NUMERIC DISPLAY "CLASS" END-IF
           CALL "D532S" USING W
           DISPLAY V
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D532S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 PA PIC X(3).
          05 PN PIC 9(3).
       PROCEDURE DIVISION USING P.
           MOVE "XYZ" TO PA
           GOBACK.
       END PROGRAM D532S.
       END PROGRAM D532W.
