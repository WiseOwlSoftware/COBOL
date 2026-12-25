      *>--- conformance-case
      *> id: pb399-evaluate-range-pointer-class-ok
      *> rules: [2002-SR-14.8.12.2-4, 2014-SR-14.9.12.2-4,
      *>    SR-14.9.13.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb399-evaluate-range-pointer-class:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399RPTR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P PIC X VALUE "B".
       01 WS-Q PIC X VALUE "A".
       01 WS-R PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE WS-P WHEN WS-Q THRU WS-R
                   DISPLAY "PTR-MATCHED"
               WHEN OTHER
                   DISPLAY "PTR-OTHER"
           END-EVALUATE.
           STOP RUN.
