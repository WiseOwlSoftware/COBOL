      *>--- conformance-case
      *> id: 1985-GR-IV_4_3_3-p2
      *> rules: [1985-GR-IV.4.3.3-p2]
      *> accept: [85, 2002, 2014]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.3 p2 (CONCEPT OF COMPUTER INDEPENDENT DATA
      *> DESCRIPTION). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-04.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.3-p2, 1985-GR-IV.4.3.4-p3: a function is an
      * elementary item of category alphanumeric or numeric; an
      * alphanumeric function's size is its definition's; integer
      * and numeric functions are used in arithmetic expressions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FUNCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC               PIC X(5) VALUE "abcde".
       01  OUT-X             PIC X(8).
       01  N                 PIC 9(4).
       01  R                 PIC 9V9(4).
       01  N-E PIC ZZZ9.
       01  R-E PIC Z9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE(SRC) TO OUT-X.
           DISPLAY "UPPER=[" OUT-X "]".
           MOVE FUNCTION REVERSE(SRC)(2:3) TO OUT-X.
           DISPLAY "REFMOD=[" OUT-X "]".
           COMPUTE N = FUNCTION LENGTH(FUNCTION REVERSE(SRC)).
           MOVE N TO N-E
           DISPLAY "LEN-ALNUM-FN=" N-E.
           COMPUTE N = FUNCTION LENGTH(SRC) * 2 + 1.
           MOVE N TO N-E
           DISPLAY "INT-FN-IN-EXPR=" N-E.
           COMPUTE R = FUNCTION SQRT(2).
           MOVE R TO R-E
           DISPLAY "NUM-FN=" R-E.
           IF FUNCTION UPPER-CASE(SRC) = "ABCDE"
               DISPLAY "ALNUM-FN-COMPARE OK".
           STOP RUN.
