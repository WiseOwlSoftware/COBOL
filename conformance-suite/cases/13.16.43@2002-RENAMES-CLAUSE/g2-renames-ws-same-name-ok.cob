      *>--- conformance-case
      *> id: g2-renames-ws-same-name-ok
      *> rules: [SR-13.18.45.3-4, 2014-SR-13.18.45.2-4,
      *>    2002-SR-13.16.43.2-4, 1985-SR-VI.5.11.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of g2-renames-ws-same-name: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2E2802E5E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 A1 PIC X(2) VALUE "a1".
           05 A2 PIC X(2) VALUE "a2".
       66  R RENAMES A1 THRU A2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY R
           STOP RUN.
