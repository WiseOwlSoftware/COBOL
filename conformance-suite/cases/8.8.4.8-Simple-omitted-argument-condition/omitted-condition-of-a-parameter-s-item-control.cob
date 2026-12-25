      *>--- conformance-case
      *> id: omitted-condition-of-a-parameter-s-item-control
      *> rules: [2002-SR-8.8.4.1.7.2-1, 2014-SR-8.8.4.1.7.2-1,
      *>    SR-8.8.4.8.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of omitted-condition-of-a-parameter-s-item: the
      *> same program with the formal parameter G in the condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMSUBI-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "OMSUBISC" AS NESTED USING OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMSUBISC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  G.
           05  G1 PIC X.
           05  G2 PIC X.
       PROCEDURE DIVISION USING OPTIONAL G.
       SUB-PARA.
           IF G IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY "GIVEN"
           END-IF
           EXIT PROGRAM.
       END PROGRAM OMSUBISC.
       END PROGRAM OMSUBI-C.
