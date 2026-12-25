      *>--- conformance-case
      *> id: message-tag-refused-evaluate-range
      *> rules: [SR-14.9.13.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: message-tag-refused-evaluate-range-ok
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR4: the
      *> operands of a range-expression shall not be of class
      *> message-tag. The control writes no range. Fails if the marked
      *> line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDEVALUATERANGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         EVALUATE T WHEN T THRU T DISPLAY "A" END-EVALUATE
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDEVALUATERANGE.
