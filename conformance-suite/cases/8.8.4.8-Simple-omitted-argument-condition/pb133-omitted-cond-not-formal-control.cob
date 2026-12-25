      *>--- conformance-case
      *> id: pb133-omitted-cond-not-formal-control
      *> rules: [2002-SR-8.8.4.1.7.2-1, 2014-SR-8.8.4.1.7.2-1,
      *>    SR-8.8.4.8.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb133-omitted-cond-not-formal: the same
      *> program with the formal parameter L-A in the condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMLINK-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "OMLINKSC" AS NESTED USING OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMLINKSC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC 9(4).
       01  L-X PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL L-A.
       SUB-PARA.
           IF L-A IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY "GIVEN"
           END-IF
           EXIT PROGRAM.
       END PROGRAM OMLINKSC.
       END PROGRAM OMLINK-C.
