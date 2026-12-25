      *>--- conformance-case
      *> id: omitted-condition-of-a-working-storage-item
      *> rules: [2002-SR-8.8.4.1.7.2-1, SR-8.8.4.8.3-1,
      *>    2014-SR-8.8.4.1.7.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: omitted-condition-of-a-working-storage-item-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMITNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF W IS OMITTED DISPLAY "W" END-IF
           DISPLAY "DONE"
           STOP RUN.
