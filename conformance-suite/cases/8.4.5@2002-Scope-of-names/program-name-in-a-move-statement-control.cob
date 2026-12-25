      *>--- conformance-case
      *> id: program-name-in-a-move-statement-control
      *> rules: [2002-SR-8.4.5.2-p1, 2014-SR-8.4.5.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of program-name-in-a-move-statement: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGMNAM-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "INNERP" TO X.
           CALL "INNERP".
           DISPLAY X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM PGMNAM-C.
