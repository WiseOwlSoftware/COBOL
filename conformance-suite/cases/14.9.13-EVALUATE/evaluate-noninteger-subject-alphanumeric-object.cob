      *>--- conformance-case
      *> id: evaluate-noninteger-subject-alphanumeric-object
      *> rules: [1985-SR-VI.6.13.3-6, 2002-SR-14.8.12.2-7,
      *>    2014-SR-14.9.12.2-7, SR-14.9.13.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: evaluate-noninteger-subject-alphanumeric-object-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 SR7a (§2014:14.9.12.2, §2002:14.8.12.2,
      *> §1985:VI.6.13.3 SR6a): each selection object shall be a valid
      *> operand for comparison with its subject. A numeric item with
      *> decimal places is not compared with an alphanumeric literal.
      *> The control makes the item an integer. Fails if the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVNIAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE N WHEN "A"
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
