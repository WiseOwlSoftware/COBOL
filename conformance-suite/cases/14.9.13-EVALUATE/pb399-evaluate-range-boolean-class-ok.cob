      *>--- conformance-case
      *> id: pb399-evaluate-range-boolean-class-ok
      *> rules: [2002-SR-14.8.12.2-4, 2014-SR-14.9.12.2-4,
      *>    SR-14.9.13.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb399-evaluate-range-boolean-class:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399RBOOL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X  PIC X(2) VALUE "01".
       01 WS-LO PIC X(2) VALUE "00".
       01 WS-HI PIC X(2) VALUE "11".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE WS-X WHEN WS-LO THRU WS-HI
                   DISPLAY "BOOL-MATCHED"
               WHEN OTHER
                   DISPLAY "BOOL-OTHER"
           END-EVALUATE.
           STOP RUN.
