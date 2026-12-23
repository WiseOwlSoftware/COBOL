      *>--- conformance-case
      *> id: pb8236_unselected_operands_of_each_edition
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The control of the pb8236 refusals: operands that the texts
      *> of 2002, 2014 and 2023 all give an IF, EVALUATE, WHEN or
      *> DEFINE directive are accepted in the false path of an IF
      *> directive (§2023:7.2.1; §2014:7.2; §2002:7.1). None is
      *> evaluated: ZZ is not defined, and nothing refuses it. The
      *> DISPLAY statement is all the program does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8236J.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>IF NOT (1 = 2 AND 1 <= 2) OR ZZ IS DEFINED
       >>END-IF
       >>IF ZZ = 1
       >>END-IF
       >>IF B"01" B-AND B"11" = B"01"
       >>END-IF
       >>EVALUATE B"01" B-XOR B"11"
       >>WHEN B-NOT B"01"
       >>END-EVALUATE
       >>EVALUATE 1 + 1
       >>WHEN 1 THRU 3
       >>END-EVALUATE
       >>DEFINE V1 AS B"01"
       >>DEFINE V2 AS X"41"
       >>DEFINE V3 AS (1 + 2) * 3
       >>DEFINE V4 AS (ZZ)
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
