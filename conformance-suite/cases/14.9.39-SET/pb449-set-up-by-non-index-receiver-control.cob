      *>--- conformance-case
      *> id: pb449-set-up-by-non-index-receiver-control
      *> rules: [SR-14.9.39.3-23, 2014-SR-14.9.35.2-23,
      *>    2002-SR-14.8.35.2-22, SR-14.9.39.3-29,
      *>    2014-SR-14.9.35.2-29]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb449-set-up-by-non-index-receiver: the receiver is
      *> a data-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB449N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N USAGE POINTER.
       01 B PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-N TO ADDRESS OF B
           SET WS-N UP BY 4
           DISPLAY "DONE"
           STOP RUN.
