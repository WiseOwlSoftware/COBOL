      *>--- conformance-case
      *> id: evaluate_one_position_expression_against_true
      *> rules: [2002-SR-14.8.12.2-6, 2014-SR-14.9.12.2-6,
      *>    SR-14.9.13.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> evaluate-one-position-object-against-condition and
      *> evaluate-one-position-subject-against-condition: against
      *> TRUE the boolean expression of one boolean character is a
      *> condition (§2023:14.9.13.3 SR6 a and b). 1 or 0 is 1, so
      *> both conditions are true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVOPTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 5.
       01 M PIC 99 VALUE 5.
       01 F1 PIC 1 VALUE B"1".
       01 F0 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE TRUE WHEN F1 B-OR F0
                DISPLAY "OBJECT"
              WHEN OTHER
                DISPLAY "NO OBJECT"
           END-EVALUATE
           EVALUATE F1 B-OR F0 WHEN TRUE
                DISPLAY "SUBJECT"
              WHEN OTHER
                DISPLAY "NO SUBJECT"
           END-EVALUATE
           STOP RUN.
