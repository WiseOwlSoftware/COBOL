      *>--- conformance-case
      *> id: w85_pb7035_numval_decimal_point_comma
      *> rules: [1989-AR-A.2.29.3-3]
      *> accept: [85, 2002]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB7035): §1989:A.2.29.3 AR3 "If the
      *> DECIMAL-POINT IS COMMA clause is specified in the
      *> SPECIAL-NAMES paragraph, a comma must be used in argument-1
      *> rather than a decimal point." With the clause in force,
      *> NUMVAL (" 12,50 CR ") is -12.50 and NUMVAL (" + 3,5 ") is
      *> +3.50 (§1989:A.2.29.3 AR1 gives the argument forms, the
      *> digit string with the comma as its decimal point, and
      *> §1989:A.2.29.4 RV1 the value it represents). WS-E is edited
      *> with the comma as its decimal point too, so each value
      *> shows as -012,50 and  003,50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC S999V99.
       01  WS-E PIC -999,99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE WS-N = FUNCTION NUMVAL (" 12,50 CR ").
           MOVE WS-N TO WS-E.
           DISPLAY WS-E.
           COMPUTE WS-N = FUNCTION NUMVAL (" + 3,5 ").
           MOVE WS-N TO WS-E.
           DISPLAY WS-E.
           STOP RUN.
