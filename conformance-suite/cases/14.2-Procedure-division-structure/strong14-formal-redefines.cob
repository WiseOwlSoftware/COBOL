      *>--- conformance-case
      *> id: strong14-formal-redefines
      *> rules: [SR-14.2.2-1, 2014-SR-14.2.2-1, 2002-SR-14.1.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14_formal_parameters_control
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR1: "The data description entry for data-name-1
      *> shall not contain a BASED clause or a REDEFINES clause." L2 is
      *> described with REDEFINES L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FPDM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       01 V PIC X(4) VALUE "EFGH".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14FPDS" AS NESTED USING W V
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FPDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC X(4) VALUE "WORK".
       LINKAGE SECTION.
       01 L PIC X(4).
       01 L2 REDEFINES L PIC X(4).
       01 M PIC X(4).
<<     PROCEDURE DIVISION USING L2 M.
       SUB-P.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14FPDS.
       END PROGRAM S14FPDM.
