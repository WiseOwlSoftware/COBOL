      *>--- conformance-case
      *> id: r85-evaluate-through-of-two-classes
      *> rules: [1985-SR-VI.6.13.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.13.3 SR4: "Two operands connected by a THROUGH
      *> phrase must be of the same class."
      *> "A" is alphanumeric and 5 numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C34.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       M.
           EVALUATE A
               WHEN "A" THRU 5 DISPLAY "M"
               WHEN OTHER DISPLAY "O"
           END-EVALUATE.
           STOP RUN.
