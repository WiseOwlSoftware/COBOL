      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L3_3
      *> rules: [2002-SR-14.7.2.2-L3.3, 2014-SR-14.8.2.2-p2,
      *>    2014-SR-14.8.2.2-L3.3, GR-14.8.3.3-L3.3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.7.2.2 (§2014:14.8.2.2, §2023:14.8.3.3),
      *> "Additionally" 3): "A national group item matches an elementary
      *> data item of usage national described with the same number of
      *> national character positions." The group has 2 + 3 positions and the
      *> returning item 5.
      *> The control of 2002-SR-14_7_2_2-L3_3-2 and
      *> returning-alphanumeric-to-a-national-group.
      *> Fails if the group is refused, or gets its positions out of order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26GR3M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES GROUP-USAGE NATIONAL.
          05 RES-A PIC N(2).
          05 RES-B PIC N(3).
       PROCEDURE DIVISION.
           CALL "A26GR3S" AS NESTED RETURNING RES
           IF RES-A = N"AB"
               DISPLAY "A AB"
           ELSE
               DISPLAY "A WRONG"
           END-IF
           IF RES-B = N"CDE"
               DISPLAY "B CDE"
           ELSE
               DISPLAY "B WRONG"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26GR3S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC N(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE N"ABCDE" TO R
           GOBACK.
       END PROGRAM A26GR3S.
       END PROGRAM A26GR3M.
