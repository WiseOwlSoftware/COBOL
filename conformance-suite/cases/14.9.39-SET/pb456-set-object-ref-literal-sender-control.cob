      *>--- conformance-case
      *> id: pb456-set-object-ref-literal-sender-control
      *> rules: [SR-14.9.39.3-8, SR-14.9.39.3-9, 2014-SR-14.9.35.2-9,
      *>    2002-SR-14.8.35.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb456-set-object-ref-literal-sender: the sending
      *> operand is an object reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB456N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET U TO NULL
           DISPLAY "DONE"
           STOP RUN.
