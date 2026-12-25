      *>--- conformance-case
      *> id: evaluate-expression-object-against-pointer
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate-expression-object-against-pointer-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR7a:
      *> "Identifiers, literals, or expressions appearing within a
      *> selection object shall be valid operands for comparison to the
      *> corresponding operand in the set of selection subjects". The
      *> subject is a data item of class pointer, which is compared only
      *> with another one or NULL. The object is an arithmetic
      *> expression. The control's subject is a numeric item.
      *> Fails if the marked line is accepted in silence.
       PROGRAM-ID. K6EVPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 M PIC 9 VALUE 4.
       01 N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE P WHEN N + 1
                DISPLAY "HIT"
             WHEN OTHER
                DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
