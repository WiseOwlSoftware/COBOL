      *>--- conformance-case
      *> id: pb7934_present_value_run_time_count
      *> rules: [AR-15.3-p6, AR-15.3-p8, 2014-AR-15.3-p8,
      *>    2002-AR-15.2-p5, 1989-AR-A.2.2-p5]
      *> accept: {from: 85}
      *> requires: [intrinsic-function-module]
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> NOT PORTABLE: the text may be read to let a table (ALL) stand
      *> only for the argument that a function repeats; that it may stand
      *> at argument-1 is the reading of WiseOwl COBOL
      *> (D-ALL-SUBSCRIPT-ARGUMENTS). table-all-as-the-repeated-argument
      *> shows the rules.
      *> kb/Work PB7934 - PRESENT-VALUE whose whole argument list is a table with
      *> a run-time count. "When ALL is specified as a subscript, the effect is
      *> as if each table element associated with that subscript position were
      *> specified", and the range of a table with an OCCURS DEPENDING ON clause
      *> is given by its object (1989 A.2.2 p5; 2002 15.2; 2014 and 2023 15.3).
      *> PRESENT-VALUE's format is ( argument-1 { argument-2 } ... ), so the first
      *> element is the rate and the rest are the amounts.
      *>   THREE  rate 1, amounts 2 and 4: 2 / 2 + 4 / 4 = 2.
      *>   TWO    rate 1, amount 2: 2 / 2 = 1.
      *>   LEAD   a written rate 0 before the table 1, 2: 0 discounts nothing,
      *>          1 + 2 = 3.
      *> A processor that counts the written table as one argument refuses the
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7934P.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 H.
          05 A PIC 9 OCCURS 2 TO 5 TIMES DEPENDING ON N.
       01 P PIC ZZ9.9999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO A(1).
           MOVE 2 TO A(2).
           MOVE 4 TO A(3).
           COMPUTE P ROUNDED = FUNCTION PRESENT-VALUE(A(ALL)).
           DISPLAY "THREE=" P.
           MOVE 2 TO N.
           COMPUTE P ROUNDED = FUNCTION PRESENT-VALUE(A(ALL)).
           DISPLAY "TWO=" P.
           COMPUTE P ROUNDED = FUNCTION PRESENT-VALUE(0 A(ALL)).
           DISPLAY "LEAD=" P.
           STOP RUN.
