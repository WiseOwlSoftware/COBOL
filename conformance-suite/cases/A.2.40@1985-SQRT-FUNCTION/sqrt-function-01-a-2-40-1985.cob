      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf42_05
      *> rules: [1989-FMT-A.2.40.2, 1989-AR-A.2.40.3-1, 1989-AR-A.2.40.3-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.40.2 - FUNCTION SQRT ( argument-1 ): one argument.
      *> §1989:A.2.40.3 AR1 - argument-1 must be class numeric: each argument
      *> below is numeric in a different form (§1989:A.2.2: literal, unsigned
      *> and signed identifier, arithmetic expression).
      *> §1989:A.2.40.3 AR2 - argument-1 zero or positive: the zero leg and the
      *> positive legs are the permitted values, accepted and evaluated.
      *> Values from §1989:A.2.40.4 RV1 (absolute value of the approximate
      *> square root), ROUNDED to 4 places:
      *>   SQRT (0)              -> 0.0000   (AR2 zero)
      *>   SQRT (16)             -> 4.0000
      *>   SQRT (0.0625)         -> 0.2500
      *>   SQRT (W) W = 2.25     -> 1.5000
      *>   SQRT (V) V = +144     -> 12.0000  (signed numeric item)
      *>   SQRT (3 * 3 + 4 * 4)  -> 5.0000   (arithmetic expression)
      *>   SQRT (2)              -> 1.4142   (1.41421356... rounded)
      *> A leg fails if a numeric form or a zero value is refused, or a
      *> value is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4205.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-W                    PIC 9V99    VALUE 2.25.
       01  WS-V                    PIC S9(3)   VALUE +144.
       01  WS-S                    PIC 9(4)V9(4).
       01  WS-SHOW                 PIC Z(3)9.9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-S ROUNDED = FUNCTION SQRT (0).
           PERFORM SHOW-PARA.
           COMPUTE WS-S ROUNDED = FUNCTION SQRT (16).
           PERFORM SHOW-PARA.
           COMPUTE WS-S ROUNDED = FUNCTION SQRT (0.0625).
           PERFORM SHOW-PARA.
           COMPUTE WS-S ROUNDED = FUNCTION SQRT (WS-W).
           PERFORM SHOW-PARA.
           COMPUTE WS-S ROUNDED = FUNCTION SQRT (WS-V).
           PERFORM SHOW-PARA.
           COMPUTE WS-S ROUNDED = FUNCTION SQRT (3 * 3 + 4 * 4).
           PERFORM SHOW-PARA.
           COMPUTE WS-S ROUNDED = FUNCTION SQRT (2).
           PERFORM SHOW-PARA.
           EXIT PROGRAM.
       SHOW-PARA.
           MOVE WS-S TO WS-SHOW.
           DISPLAY WS-SHOW.
       END PROGRAM G85BF4205.
      *>--- test
      *> id: 1989-RV-A_2_40_1-p1
      *> rules: [1989-RV-A.2.40.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.40.1 p1 (THE SQRT FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21SQRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION SQRT(16).
           IF NOT (R = 4)
               DISPLAY "BAD SQ1" MOVE 1 TO E.
           COMPUTE R = FUNCTION SQRT(2).
           IF NOT (R >= 1.414213 AND R < 1.414214)
               DISPLAY "BAD SQ2" MOVE 1 TO E.
           COMPUTE W = FUNCTION SQRT(16) + 0.
           IF E = 0 DISPLAY "S21SQRT OK" ELSE DISPLAY "S21SQRT FAIL".
           EXIT PROGRAM.
       END PROGRAM S21SQRT.
      *>--- test
      *> id: 1989-RV-A_2_40_4-1
      *> rules: [1989-RV-A.2.40.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.40.4 RV1 (THE SQRT FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SQRT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ARG                  PIC 9(4)V9(4) VALUE 2.25.
       01  WS-SIDE                 PIC 9(2)      VALUE 12.
       01  WS-ROOT                 PIC S9(4)V9(4).
       01  WS-SHOW                 PIC +9(4).9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-ROOT ROUNDED = FUNCTION SQRT (0).
           PERFORM SHOW-PARA.
           COMPUTE WS-ROOT ROUNDED = FUNCTION SQRT (1).
           PERFORM SHOW-PARA.
           COMPUTE WS-ROOT ROUNDED = FUNCTION SQRT (16).
           PERFORM SHOW-PARA.
           COMPUTE WS-ROOT ROUNDED = FUNCTION SQRT (WS-ARG).
           PERFORM SHOW-PARA.
           COMPUTE WS-ROOT ROUNDED = FUNCTION SQRT (0.0625).
           PERFORM SHOW-PARA.
           COMPUTE WS-ROOT ROUNDED = FUNCTION SQRT (2).
           PERFORM SHOW-PARA.
           COMPUTE WS-ROOT ROUNDED =
               FUNCTION SQRT (WS-SIDE * WS-SIDE).
           PERFORM SHOW-PARA.
           IF FUNCTION SQRT (9) < 0
               DISPLAY "SQRT 9 IS NEGATIVE"
           ELSE
               DISPLAY "SQRT 9 IS NOT NEGATIVE".
           EXIT PROGRAM.
       SHOW-PARA.
           MOVE WS-ROOT TO WS-SHOW.
           DISPLAY WS-SHOW.
       END PROGRAM SQRT85.
