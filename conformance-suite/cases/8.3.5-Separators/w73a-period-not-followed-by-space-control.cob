      *>--- conformance-case
      *> id: w73a-period-not-followed-by-space-control
      *> rules: [SR-8.3.5-3, 2014-SR-8.3.2-3, 2002-SR-8.3.2-3,
      *>    1985-SR-IV.4.2.1-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of w73a-period-not-followed-by-space: the same
      *> program with the space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73APD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X VALUE "5".
       01 M PIC X VALUE "7".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY N. DISPLAY M.
           DISPLAY N M.
           STOP RUN.
