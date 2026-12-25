      *>--- conformance-case
      *> id: strong02-returning-numeric-into-group
      *> rules: [SR-14.8.3.2-p1, 2014-SR-14.8.2.1-p1,
      *>    2002-SR-14.7.2.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_returning_group_and_elementary
      *> source-format: fixed
      *>---
      *> §2014:14.8.2.1 p1 (§2002:14.7.2.1, §2023:14.8.3.2): "If either
      *> the sending or the receiving operand is an alphanumeric group
      *> item", "the corresponding returning item shall be an
      *> alphanumeric group item or an elementary item of category
      *> alphanumeric". The receiving operand is a group of four bytes,
      *> and the returning item of the called program is an elementary
      *> item of the same length but of category numeric.
      *> Fails if the marked line is accepted in silence.
       PROGRAM-ID. S02RGA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W.
          05 W1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S02RGB" AS NESTED RETURNING W
           DISPLAY W1
           STOP RUN.
       PROGRAM-ID. S02RGB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION RETURNING L.
       MAIN-P.
           MOVE 12 TO L
           GOBACK.
       END PROGRAM S02RGB.
       END PROGRAM S02RGA.
