      *>--- conformance-case
      *> id: suite23_compile_time_result_is_truncated
      *> rules: [GR-7.3.6.3-3, GR-7.3.11.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.6.3 GR3: "The final result of the arithmetic
      *> expression shall be truncated to the integer part of the value
      *> as specified in 15.49, INTEGER-PART function, and the
      *> resultant value shall be considered to be an integer numeric
      *> literal."
      *> 7 / 2 is 3.5 and its integer part 3; (0 - 7) / 2 is -3.5 and
      *> its integer part -3, where a result rounded down is -4. The
      *> constant is an integer literal, so it can be the size in a
      *> picture character-string. The same holds for a compilation
      *> variable and in a constant conditional expression. Each
      *> expression divides once and last, so its one intermediate
      *> result is an integer and no rounding of it (§2023:7.3.6.2
      *> SR2) can change the final one.
      *> Fails if the result is rounded (4 and -4), rounded down (-4)
      *> or keeps its fraction (the picture is refused).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23CTTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-HALF CONSTANT AS 7 / 2.
       01 C-NEG CONSTANT AS (0 - 7) / 2.
       01 W-SIZE PIC X(C-HALF).
       01 W-E PIC -9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE C-HALF TO W-E
           DISPLAY "HALF " W-E
           MOVE C-NEG TO W-E
           DISPLAY "NEG " W-E
           MOVE "ABCDEFG" TO W-SIZE
           DISPLAY "SIZE " W-SIZE
       >>DEFINE V AS (0 - 7) / 2
       >>IF V = -3
           DISPLAY "VARIABLE"
       >>ELSE
           DISPLAY "VARIABLE WRONG"
       >>END-IF
       >>IF 7 / 2 = 3
           DISPLAY "CONDITION"
       >>ELSE
           DISPLAY "CONDITION WRONG"
       >>END-IF
           STOP RUN.
