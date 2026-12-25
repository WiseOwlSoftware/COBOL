      *>--- conformance-case
      *> id: strong14-formal-repeated
      *> rules: [SR-14.2.2-1, 2014-SR-14.2.2-1, 2002-SR-14.1.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14_formal_parameters_control
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR1: "A particular user-defined word shall not
      *> appear more than once as data-name-1." L is written twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FPBM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       01 V PIC X(4) VALUE "EFGH".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14FPBS" AS NESTED USING W V
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FPBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC X(4) VALUE "WORK".
       LINKAGE SECTION.
       01 L PIC X(4).
       01 L2 REDEFINES L PIC X(4).
       01 M PIC X(4).
<<     PROCEDURE DIVISION USING L L.
       SUB-P.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14FPBS.
       END PROGRAM S14FPBM.
