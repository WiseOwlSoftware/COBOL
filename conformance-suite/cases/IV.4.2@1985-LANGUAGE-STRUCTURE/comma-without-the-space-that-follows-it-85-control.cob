      *>--- conformance-case
      *> id: comma-without-the-space-that-follows-it-85-control
      *> rules: [SR-8.3.5-2, 2014-SR-8.3.2-2, 2002-SR-8.3.2-2,
      *>    1985-SR-IV.4.2.1-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of comma-without-the-space-that-follows-it-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMGLUE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X VALUE "0".
       01 M PIC X VALUE "0".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "1" TO N, M.
           DISPLAY N M.
           STOP RUN.
