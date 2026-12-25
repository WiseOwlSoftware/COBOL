      *>--- conformance-case
      *> id: omitted-condition-of-an-outer-parameter
      *> rules: [2002-SR-8.8.4.1.7.2-1, 2014-SR-8.8.4.1.7.2-1,
      *>    SR-8.8.4.8.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: omitted-condition-of-an-outer-parameter-control
      *>---
      *> §2002:8.8.4.1.7.2 SR1: "Data-name-1 shall be a formal parameter
      *> defined in the source element in which this condition is
      *> specified." A is a formal parameter of the containing program,
      *> and its name is global; the condition stands in the contained
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMCONT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "OMCONT2" AS NESTED USING OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMCONT2.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A GLOBAL PIC X.
       PROCEDURE DIVISION USING OPTIONAL A.
       MAIN-PARA.
           CALL "OMCONT3"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMCONT3.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF A IS OMITTED DISPLAY "OMITTED" END-IF
           GOBACK.
       END PROGRAM OMCONT3.
       END PROGRAM OMCONT2.
       END PROGRAM OMCONT.
