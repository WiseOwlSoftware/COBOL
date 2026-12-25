      *>--- conformance-case
      *> id: returning-alphanumeric-to-a-national-group
      *> rules: [GR-14.8.3.3-L3.3, 2014-SR-14.8.2.2-L3.3,
      *>    2002-SR-14.7.2.2-L3.3]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the 2023 text states the exception among its general
      *>    rules; both operands are in the compilation group"}
      *> control: 2002-SR-14_7_2_2-L3_3
      *> source-format: fixed
      *>---
      *> §2002:14.7.2.2 (§2014:14.8.2.2, §2023:14.8.3.3),
      *> "Additionally" 3): "A national group item matches an elementary
      *> data item of usage national described with the same number of
      *> national character positions." The group has 5 positions; the
      *> returning item has 5 characters of usage display.
      *> A compiler that takes the group for an alphanumeric group of 5
      *> characters accepts the marked line. Fails if it is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26GU3M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES GROUP-USAGE NATIONAL.
          05 RES-A PIC N(2).
          05 RES-B PIC N(3).
       PROCEDURE DIVISION.
<<         CALL "A26GU3S" AS NESTED RETURNING RES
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
       PROGRAM-ID. A26GU3S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "ABCDE" TO R
           GOBACK.
       END PROGRAM A26GU3S.
       END PROGRAM A26GU3M.
