      *>--- conformance-case
      *> id: l1c09_overlap_same_entry
      *> rules: [GR-14.6.10-2, 1985-GR-VI.6.8.4-4, 2014-GR-14.6.9-2,
      *>    2014-GR-14.9.2.3-1, 2014-FMT-14.9.40.1]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.6.10 GR2 — overlapping operands described by the same
      *> data description entry give the no-sharing result.
      *> Rule: "When the data items are described by the same data
      *> description entry, the result of the statement is the same as
      *> if the data items shared no part of their respective storage
      *> areas."
      *> cite.py: OK  §2023:14.6.10 GR2  (Overlapping operands)
      *> cite.py: OK  §2023:14.9.2.4 GR1  (General rules) ADD format 1: "the
      *>          sum of such operands. The sum of the initial
      *>            evaluation
      *>          and the value of the data item referenced by
      *>          identifier-2 is stored as the new value"
      *> Each statement below names ONE entry as both sending and
      *> receiving operand; the expected value is what the statement
      *> yields when the sending operand is a separate copy:
      *>   A=7:  ADD A TO A          -> 7 + 7 = 14          "A=  14"
      *>   B=3:  MULTIPLY B BY B     -> 3 * 3 = 9           "B=   9"
      *>   N=10: ADD N N N TO N      -> initial evaluation
      *>         10+10+10 = 30, + 10 = 40 (a store after each
      *>         addend would give 80)                      "N=  40"
      *>   N=40: DIVIDE N INTO N     -> 40 / 40 = 1         "N=   1"
      *>   N=10: SUBTRACT N FROM N   -> 10 - 10 = 0         "N=   0"
      *>   C=5:  COMPUTE C = C * 2 + C / 5 -> 10 + 1 = 11.00
      *>         (PIC 9(3)V99 DISPLAY shows digits only)    "C=01100"
      *>   E(2)="XYZ042", I=J=2: MOVE E (I) TO E (J) -> the
      *>         same occurrence, unchanged                 "E=XYZ042"
      *>   G="ABCD1234": MOVE G TO G -> unchanged           "G=ABCD1234"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 7.
       01 B PIC 9(4) VALUE 3.
       01 N PIC 9(4) VALUE 10.
       01 C PIC 9(3)V99 VALUE 5.
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 2.
       01 TBL.
          05 E PIC X(6) OCCURS 3 TIMES.
       01 G PIC X(8) VALUE "ABCD1234".
       01  A-E PIC ZZZ9.
       01  B-E PIC ZZZ9.
       01  N-E PIC ZZZ9.
       01  C-E PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD A TO A.
           MOVE A TO A-E
           DISPLAY "A=" A-E.
           MULTIPLY B BY B.
           MOVE B TO B-E
           DISPLAY "B=" B-E.
           ADD N N N TO N.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           DIVIDE N INTO N.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           MOVE 10 TO N.
           SUBTRACT N FROM N.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
           COMPUTE C = C * 2 + C / 5.
           MOVE C TO C-E
           DISPLAY "C=" C-E.
           MOVE "ABC001" TO E (1).
           MOVE "XYZ042" TO E (2).
           MOVE "QQQ999" TO E (3).
           MOVE E (I) TO E (J).
           DISPLAY "E=" E (2).
           MOVE G TO G.
           DISPLAY "G=" G.
           STOP RUN.
