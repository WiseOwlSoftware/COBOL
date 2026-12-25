      *>--- conformance-case
      *> id: 2014-SR-14_9_24_2-1-2-control
      *> rules: [2014-SR-14.9.24.2-1, 2002-SR-14.8.24.2-1,
      *>    SR-14.9.25.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_24_2-1-2: the receiving item is
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOBJECTRECEIVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 Y PIC X(8).
       01 X PIC X(8) VALUE "ABCDEFGH".
       PROCEDURE DIVISION.
           MOVE X TO Y
           DISPLAY Y
           STOP RUN.
