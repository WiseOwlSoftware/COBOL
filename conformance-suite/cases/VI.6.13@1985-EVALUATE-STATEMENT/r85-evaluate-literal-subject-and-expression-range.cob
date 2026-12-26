      *>--- conformance-case
      *> id: r85-evaluate-literal-subject-and-expression-range
      *> rules: [1985-FMT-VI.6.13.2, 1985-GR-VI.6.13.4-1,
      *>    1985-GR-VI.6.13.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.13.2: a selection subject may be a literal, and the
      *> operands of a THROUGH phrase may be arithmetic expressions.
      *> N is 4. The ranges are 5 to 7, 2 to 3 and 3 to 5, both ends
      *> included (§1985:VI.6.13.4 GR1g), so the literal 4 is in the
      *> third. The literal "B" is not equal to X, which is "A", and is
      *> in the range X to Y, "A" to "C".
      *> Arithmetic-expression-3 and -4: after ALSO, 4 is not in the
      *> range 5 to 7 and is in the range 3 to 5. Fails if a range
      *> after ALSO takes only identifiers and literals, or if only its
      *> first end is evaluated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVLX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 4.
       01  X PIC X VALUE "A".
       01  Y PIC X VALUE "C".
       PROCEDURE DIVISION.
       P1.
           EVALUATE 4 ALSO N
               WHEN N + 1 THRU N + 3 ALSO ANY DISPLAY "5 TO 7"
               WHEN N - 2 THRU N - 1 ALSO ANY DISPLAY "2 TO 3"
               WHEN N - 1 THROUGH N + 1 ALSO N DISPLAY "3 TO 5"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE.
           EVALUATE "B"
               WHEN X DISPLAY "A"
               WHEN X THRU Y DISPLAY "A TO C"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE.
           EVALUATE X ALSO N
               WHEN "A" ALSO N + 1 THRU N + 3
                   DISPLAY "ALSO 5 TO 7"
               WHEN "A" ALSO N - 1 THROUGH N + 1
                   DISPLAY "ALSO 3 TO 5"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
