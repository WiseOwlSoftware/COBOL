      *>--- conformance-case
      *> id: argument-count-none-for-a-formal-control
      *> rules: [SR-14.8.2.1-p1, 2014-SR-14.8.1-p1, 2002-SR-14.7.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of argument-count-none-for-a-formal: the CALL passes the
      *> one argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGNONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "ARGNONES" AS NESTED USING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGNONES.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION USING X.
       SUB-P.
           DISPLAY X.
       END PROGRAM ARGNONES.
       END PROGRAM ARGNONE.
