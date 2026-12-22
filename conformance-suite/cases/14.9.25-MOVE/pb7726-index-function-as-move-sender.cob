      *>--- conformance-case
      *> id: pb7726-index-function-as-move-sender
      *> rules: [SR-14.9.25.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> MAX over index data items is an index function (§2002:15.1
      *> GR6, §2014:15.2 GR6, §2023:15.2 item 6), and MOVE takes no
      *> operand of class index (§2002:14.8.24.2 SR1, §2014:14.9.24.2
      *> SR1, §2023:14.9.25.3 SR1). (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I USAGE INDEX.
       01 J USAGE INDEX.
       01 A PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION MAX(I J) TO A.
           STOP RUN.
