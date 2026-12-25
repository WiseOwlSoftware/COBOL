      *>--- conformance-case
      *> id: omitted-condition-of-a-working-storage-item-control
      *> rules: [2002-SR-8.8.4.1.7.2-1, SR-8.8.4.8.3-1,
      *>    2014-SR-8.8.4.1.7.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> omitted-condition-of-a-working-storage-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMITNF-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W = SPACES DISPLAY "W" END-IF
           DISPLAY "DONE"
           STOP RUN.
