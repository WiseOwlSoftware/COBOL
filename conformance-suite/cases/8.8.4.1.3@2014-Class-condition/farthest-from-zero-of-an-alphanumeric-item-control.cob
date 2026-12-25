      *>--- conformance-case
      *> id: farthest-from-zero-of-an-alphanumeric-item-control
      *> rules: [2014-SR-8.8.4.1.3.2-6, SR-8.8.4.4.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of
      *> farthest-from-zero-of-an-alphanumeric-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSFARX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "999".
       01  N PIC 9(3) VALUE 999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF N IS FARTHEST-FROM-ZERO DISPLAY "T" END-IF
           STOP RUN.
