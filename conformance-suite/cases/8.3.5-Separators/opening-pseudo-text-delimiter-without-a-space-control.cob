      *>--- conformance-case
      *> id: opening-pseudo-text-delimiter-without-a-space-control
      *> rules: [2002-SR-8.3.2-8, 2014-SR-8.3.2-8, SR-8.3.5-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of opening-pseudo-text-delimiter-without-a-space:
      *> the delimiter is preceded by a space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSPOPNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE ==XX1== BY ==AAA==.
           DISPLAY XX1.
           STOP RUN.
