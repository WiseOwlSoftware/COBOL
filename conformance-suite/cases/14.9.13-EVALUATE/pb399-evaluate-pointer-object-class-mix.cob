      *>--- conformance-case
      *> id: pb399-evaluate-pointer-object-class-mix
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb399-evaluate-pointer-object-class-mix-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR7: each
      *> selection object shall correspond to the selection subject at
      *> the same position. a): an object shall be a valid operand for
      *> comparison with its subject. The subject is a pointer and the
      *> object alphanumeric. The control makes both alphanumeric. Fails
      *> if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399EQPX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P USAGE POINTER.
       01 WS-X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
<<         EVALUATE WS-P WHEN WS-X
                   DISPLAY "EQ-MATCHED"
               WHEN OTHER
                   DISPLAY "EQ-OTHER"
           END-EVALUATE.
           STOP RUN.
