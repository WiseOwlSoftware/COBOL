      *>--- conformance-case
      *> id: evaluate-partial-expression-forms-no-condition
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate-partial-expression-forms-no-condition-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 SR7 d (§2014:14.9.12.2, §2002:14.8.12.2):
      *> partial-expression-1 shall be words that, preceded by the
      *> subject, give a conditional expression. N is numeric, so N
      *> ALPHABETIC is no class condition. The control makes N
      *> alphanumeric. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVPANC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 123.
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE N WHEN ALPHABETIC
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
