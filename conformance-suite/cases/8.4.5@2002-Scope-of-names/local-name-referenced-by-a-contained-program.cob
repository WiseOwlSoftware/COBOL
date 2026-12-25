      *>--- conformance-case
      *> id: local-name-referenced-by-a-contained-program
      *> rules: [2002-SR-8.4.5.1-p1, 2014-SR-8.4.5.1-p1,
      *>    2002-GR-8.4.5.1.1-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014], why: "a name described
      *>    without the GLOBAL clause is not a global name, so the
      *>    contained program refers to a name it does not have"}
      *> control: local-name-referenced-by-a-contained-program-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LOC PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
           CALL "LOCIN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCIN.
       PROCEDURE DIVISION.
<<         DISPLAY LOC
           EXIT PROGRAM.
       END PROGRAM LOCIN.
       END PROGRAM LOCOUT.
