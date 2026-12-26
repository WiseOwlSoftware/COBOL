      *>--- conformance-case
      *> id: default-noninteger-of-an-alphanumeric-subject-control
      *> rules: [SR-13.18.17.3-2, 2014-SR-13.18.17.2-2,
      *>    2002-SR-13.16.16.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of default-noninteger-of-an-alphanumeric-subject:
      *> WS-S is an integer item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFALNNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S PIC 9(2) VALUE 15.
<<     01 SUBJ PIC X(3) DEFAULT WS-S.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
