      *>--- conformance-case
      *> id: evaluate-one-position-subject-against-condition
      *> rules: [2002-SR-14.8.12.2-6, 2014-SR-14.9.12.2-6,
      *>    SR-14.9.13.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate_one_position_expression_against_true
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 SR6 d) (§2014:14.9.12.2 SR6, §2002:14.8.12.2
      *> SR6): "If the selection object is other than TRUE or FALSE
      *> and the selection subject is a boolean expression that
      *> results in one boolean character, the selection subject is
      *> treated as a boolean expression and therefore
      *> boolean-expression-1."
      *> The marked statement has a condition as its object, and the
      *> table of permissible combinations leaves the pair of a
      *> boolean expression and a condition blank. With the object
      *> TRUE the same subject is condition-1 (SR6 b). A compiler
      *> that takes it for a condition against each object that has a
      *> truth value accepts the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVOPSC.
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
<<         EVALUATE F1 B-OR F0 WHEN M = 5
                DISPLAY "SUBJECT"
              WHEN OTHER
                DISPLAY "NO SUBJECT"
           END-EVALUATE
           STOP RUN.
