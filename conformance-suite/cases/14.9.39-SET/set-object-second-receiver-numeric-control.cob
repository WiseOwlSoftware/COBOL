      *>--- conformance-case
      *> id: set-object-second-receiver-numeric-control
      *> rules: [SR-14.9.39.3-8, 2014-SR-14.9.35.2-8,
      *>    2002-SR-14.8.35.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-object-second-receiver-numeric: both receivers
      *> are object references, and both become null.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETOBJ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 V USAGE OBJECT REFERENCE.
       01 W USAGE OBJECT REFERENCE.
       01 N4 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET U TO NULL
           SET V W TO U
           IF V = NULL DISPLAY "NULL" END-IF
           STOP RUN.
