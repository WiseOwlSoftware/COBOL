      *>--- conformance-case
      *> id: message-tag-refused-evaluate-range-ok
      *> rules: [SR-14.9.13.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> The control of message-tag-refused-evaluate-range:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDEVALUATE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE T WHEN T DISPLAY "A" END-EVALUATE
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDEVALUATE-C.
