      *>--- conformance-case
      *> id: semicolon-without-the-space-that-follows-it-control
      *> rules: [SR-8.3.5-2, 2014-SR-8.3.2-2, 2002-SR-8.3.2-2,
      *>    1985-SR-IV.4.2.1-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of semicolon-without-the-space-that-follows-it:
      *> the same program with the space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEMGLUE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X VALUE "5".
       01 M PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1" TO N; M.
           DISPLAY N M.
           STOP RUN.
