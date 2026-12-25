      *>--- conformance-case
      *> id: evaluate-noninteger-subject-alphanumeric-range
      *> rules: [1985-SR-VI.6.13.3-6, 2002-SR-14.8.12.2-7,
      *>    2014-SR-14.9.12.2-7, SR-14.9.13.3-7]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: evaluate-noninteger-subject-alphanumeric-range-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.13.3 SR6a: "Identifiers, literals, or arithmetic
      *> expressions appearing within a selection object must be valid
      *> operands for comparison to the corresponding operand in the
      *> set of selection subjects." (SR7a of §2002:14.8.12.2,
      *> §2014:14.9.12.2 and §2023:14.9.13.3 says the same.)
      *> The selection object is a range whose ends are alphanumeric
      *> literals, one and the same so that no collating sequence
      *> decides what it holds, and a numeric item with decimal places
      *> is not compared with an alphanumeric literal. Fails if the
      *> marked line is accepted in silence, as by a compiler that
      *> checks a single object against its subject but not the ends
      *> of a range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVNIAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9V9 VALUE 1.5.
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE N WHEN "A" THRU "A"
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE
           STOP RUN.
