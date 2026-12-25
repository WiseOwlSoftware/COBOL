      *>--- conformance-case
      *> id: pb399-evaluate-range-boolean-class
      *> rules: [2002-SR-14.8.12.2-4, 2014-SR-14.9.12.2-4,
      *>    SR-14.9.13.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb399-evaluate-range-boolean-class-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR4: the two
      *> operands of a range-expression shall be of the same class and
      *> shall not be of class boolean, object or pointer (nor
      *> message-tag, §2023). Both are boolean, as the subject is. The
      *> control makes all three alphanumeric. Fails if the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399RBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X  PIC 1(2) VALUE B"01".
       01 WS-LO PIC 1(2) VALUE B"00".
       01 WS-HI PIC 1(2) VALUE B"11".
       PROCEDURE DIVISION.
       MAIN.
<<         EVALUATE WS-X WHEN WS-LO THRU WS-HI
                   DISPLAY "BOOL-MATCHED"
               WHEN OTHER
                   DISPLAY "BOOL-OTHER"
           END-EVALUATE.
           STOP RUN.
