      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L3_3-2
      *> rules: [2002-SR-14.7.2.2-L3.3, 2014-SR-14.8.2.2-p2,
      *>    2014-SR-14.8.2.2-L3.3, GR-14.8.3.3-L3.3]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the 2023 text states the exception among its general
      *>    rules; both operands are in the compilation group"}
      *> control: 2002-SR-14_7_2_2-L3_3
      *> source-format: fixed
      *>---
      *> §2002:14.7.2.2 (§2014:14.8.2.2, §2023:14.8.3.3),
      *> "Additionally" 3): "A national group item matches an elementary
      *> data item of usage national described with the same number of
      *> national character positions." The group has 2 + 4 positions and the
      *> returning item 5.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26GX3M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES GROUP-USAGE NATIONAL.
          05 RES-A PIC N(2).
          05 RES-B PIC N(4).
       PROCEDURE DIVISION.
<<         CALL "A26GX3S" AS NESTED RETURNING RES
           DISPLAY "OK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26GX3S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC N(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE N"ABCDE" TO R
           GOBACK.
       END PROGRAM A26GX3S.
       END PROGRAM A26GX3M.
