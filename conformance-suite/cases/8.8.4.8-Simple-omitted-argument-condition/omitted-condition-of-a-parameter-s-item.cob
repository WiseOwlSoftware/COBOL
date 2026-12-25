      *>--- conformance-case
      *> id: omitted-condition-of-a-parameter-s-item
      *> rules: [2002-SR-8.8.4.1.7.2-1, 2014-SR-8.8.4.1.7.2-1,
      *>    SR-8.8.4.8.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: omitted-condition-of-a-parameter-s-item-control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.8.3 SR1 (§2002:8.8.4.1.7.2 SR1, §2014:8.8.4.1.7.2
      *> SR1): "Data-name-1 shall be a formal parameter defined in the
      *> source element in which this condition is specified." G1, the
      *> item of the marked condition, is subordinate to the formal
      *> parameter G and is no formal parameter itself. Fails if any
      *> item of the record of a parameter is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMSUBI.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "OMSUBIS" AS NESTED USING OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMSUBIS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  G.
           05  G1 PIC X.
           05  G2 PIC X.
       PROCEDURE DIVISION USING OPTIONAL G.
       SUB-PARA.
<<         IF G1 IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY "GIVEN"
           END-IF
           EXIT PROGRAM.
       END PROGRAM OMSUBIS.
       END PROGRAM OMSUBI.
