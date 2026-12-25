      *>--- conformance-case
      *> id: program-name-in-a-move-statement
      *> rules: [2002-SR-8.4.5.2-p1, 2014-SR-8.4.5.2-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: program-name-in-a-move-statement-control
      *>---
      *> §2002:8.4.5.2 p1: "A program-name may be referenced only by the
      *> CALL statement, the CANCEL statement, the
      *> program-address-identifier, and the end program marker." INNERP
      *> is the name of the contained program and of nothing else.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGMNAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE INNERP TO X.
           CALL "INNERP".
           DISPLAY X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM PGMNAM.
