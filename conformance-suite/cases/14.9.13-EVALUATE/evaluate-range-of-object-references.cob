      *>--- conformance-case
      *> id: evaluate-range-of-object-references
      *> rules: [2002-SR-14.8.12.2-4, 2014-SR-14.9.12.2-4,
      *>    SR-14.9.13.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: evaluate-range-of-object-references-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR4: the two
      *> operands of a range-expression shall be of the same class and
      *> shall not be of class boolean, object or pointer (nor
      *> message-tag, §2023). Both are object references. The control
      *> makes them alphanumeric. Fails if the marked line is accepted
      *> in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVRGOB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EVRGOBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE EVRGOBC.
       01 LO USAGE OBJECT REFERENCE EVRGOBC.
       01 HI USAGE OBJECT REFERENCE EVRGOBC.
       PROCEDURE DIVISION.
       MAIN-P.
<<         EVALUATE S WHEN LO THRU HI
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
       END PROGRAM EVRGOB.
       IDENTIFICATION DIVISION.
       CLASS-ID. EVRGOBC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EVRGOBC.
