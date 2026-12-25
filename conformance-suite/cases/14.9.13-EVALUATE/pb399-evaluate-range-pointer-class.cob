      *>--- conformance-case
      *> id: pb399-evaluate-range-pointer-class
      *> rules: [2002-SR-14.8.12.2-4, 2014-SR-14.9.12.2-4,
      *>    SR-14.9.13.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb399-evaluate-range-pointer-class-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR4: the two
      *> operands of a range-expression shall be of the same class and
      *> shall not be of class boolean, object or pointer (nor
      *> message-tag, §2023). Both are pointers. The control makes them
      *> alphanumeric. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399RPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P USAGE POINTER.
       01 WS-Q USAGE POINTER.
       01 WS-R USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
<<         EVALUATE WS-P WHEN WS-Q THRU WS-R
                   DISPLAY "PTR-MATCHED"
               WHEN OTHER
                   DISPLAY "PTR-OTHER"
           END-EVALUATE.
           STOP RUN.
