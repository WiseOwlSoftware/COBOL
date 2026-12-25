      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-3-2
      *> rules: [2002-GR-14.8.46.3-3, 2014-GR-14.9.46.3-3,
      *>    GR-14.9.50.4-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.3 GR3 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR3:
      *> same as if a separate VALIDATE statement had been written for
      *> each identifier-1 in the same order; the last DESTINATION move
      *> into TARGET wins, but TARGET is unedited numeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IN-A.
           05  A-NUM PIC 9(3) DESTINATION TARGET.
       01  IN-B.
           05  B-NUM PIC 9(3) DESTINATION TARGET.
       01  TARGET PIC 9(3) VALUE ZERO.
       01  TARGET-ED PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "111" TO IN-A
           MOVE "222" TO IN-B
           VALIDATE IN-A IN-B
           MOVE TARGET TO TARGET-ED
           DISPLAY TARGET-ED
           VALIDATE IN-B IN-A
           MOVE TARGET TO TARGET-ED
           DISPLAY TARGET-ED
           STOP RUN.
