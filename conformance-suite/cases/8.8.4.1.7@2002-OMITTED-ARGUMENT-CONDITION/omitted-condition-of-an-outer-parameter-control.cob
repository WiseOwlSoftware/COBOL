      *>--- conformance-case
      *> id: omitted-condition-of-an-outer-parameter-control
      *> rules: [2002-SR-8.8.4.1.7.2-1, 2014-SR-8.8.4.1.7.2-1,
      *>    SR-8.8.4.8.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> omitted-condition-of-an-outer-parameter:
      *> the condition stands in the program whose parameter A is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMCONTC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "OMCONTC2" AS NESTED USING OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMCONTC2.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A GLOBAL PIC X.
       PROCEDURE DIVISION USING OPTIONAL A.
       MAIN-PARA.
           IF A IS OMITTED DISPLAY "OMITTED" END-IF
           CALL "OMCONTC3"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMCONTC3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "INNER"
           GOBACK.
       END PROGRAM OMCONTC3.
       END PROGRAM OMCONTC2.
       END PROGRAM OMCONTC.
