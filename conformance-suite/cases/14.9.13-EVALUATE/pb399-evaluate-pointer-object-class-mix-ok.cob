      *>--- conformance-case
      *> id: pb399-evaluate-pointer-object-class-mix-ok
      *> rules: [2002-SR-14.8.12.2-7, 2014-SR-14.9.12.2-7,
      *>    SR-14.9.13.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb399-evaluate-pointer-object-class-mix:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399EQPX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P PIC X(3) VALUE "ABC".
       01 WS-X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE WS-P WHEN WS-X
                   DISPLAY "EQ-MATCHED"
               WHEN OTHER
                   DISPLAY "EQ-OTHER"
           END-EVALUATE.
           STOP RUN.
