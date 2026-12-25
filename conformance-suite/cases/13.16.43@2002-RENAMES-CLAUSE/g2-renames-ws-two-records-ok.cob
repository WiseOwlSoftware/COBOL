      *>--- conformance-case
      *> id: g2-renames-ws-two-records-ok
      *> rules: [SR-13.18.45.3-4, 2014-SR-13.18.45.2-4,
      *>    2002-SR-13.16.43.2-4, 1985-SR-VI.5.11.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of g2-renames-ws-two-records: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C264E2C93A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 A1 PIC X(2) VALUE "a1".
           05 A2 PIC X(2) VALUE "a2".
           05 B1 PIC X(2).
       66  R RENAMES A1 THRU B1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE"
           STOP RUN.
