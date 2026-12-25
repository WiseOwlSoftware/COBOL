      *>--- conformance-case
      *> id: hierarchical_levels_evaluated_in_order
      *> rules: [GR-8.8.4.13-p1, GR-8.8.4.13-1, GR-8.8.4.9-T1.3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> 8.8.4.13: "the evaluation of the conditions within an entire
      *> complex condition begins at the left of the entire complex
      *> condition"; GR1: evaluation of a hierarchical level
      *> terminates as soon as its truth value is determined. The
      *> function displays the name of each operand it evaluates.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 NM PIC X.
       01 RV PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING NM RV RETURNING R.
           DISPLAY "EVAL " NM
           MOVE RV TO R
           GOBACK.
       END FUNCTION TRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEVELS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9 VALUE 1.
       01 F PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
      *> implicit levels: A OR (B AND C): A true ends the outer level
           DISPLAY "1"
           IF FUNCTION TRC("A", T) = 1 OR FUNCTION TRC("B", T) = 1
              AND FUNCTION TRC("C", T) = 1
               DISPLAY "T" ELSE DISPLAY "F" END-IF
      *> A OR (B AND C): B false ends the inner level only
           DISPLAY "2"
           IF FUNCTION TRC("A", F) = 1 OR FUNCTION TRC("B", F) = 1
              AND FUNCTION TRC("C", T) = 1
               DISPLAY "T" ELSE DISPLAY "F" END-IF
      *> (A AND B) OR C: A false skips B, C is evaluated
           DISPLAY "3"
           IF FUNCTION TRC("A", F) = 1 AND FUNCTION TRC("B", T) = 1
              OR FUNCTION TRC("C", T) = 1
               DISPLAY "T" ELSE DISPLAY "F" END-IF
      *> explicit level: A AND (B OR C)
           DISPLAY "4"
           IF FUNCTION TRC("A", T) = 1 AND
              (FUNCTION TRC("B", T) = 1 OR FUNCTION TRC("C", T) = 1)
               DISPLAY "T" ELSE DISPLAY "F" END-IF
      *> A OR (B XOR (C AND D)): XOR needs both sides
           DISPLAY "5"
           IF FUNCTION TRC("A", F) = 1 OR FUNCTION TRC("B", T) = 1
              XOR FUNCTION TRC("C", F) = 1
              AND FUNCTION TRC("D", T) = 1
               DISPLAY "T" ELSE DISPLAY "F" END-IF
      *> A true: the XOR level is not evaluated
           DISPLAY "6"
           IF FUNCTION TRC("A", T) = 1 OR FUNCTION TRC("B", T) = 1
              XOR FUNCTION TRC("C", T) = 1
               DISPLAY "T" ELSE DISPLAY "F" END-IF
      *> NOT of an explicit level
           DISPLAY "7"
           IF NOT (FUNCTION TRC("A", F) = 1 AND FUNCTION TRC("B", T) =
              1) AND FUNCTION TRC("C", F) = 1
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
       END PROGRAM LEVELS.
