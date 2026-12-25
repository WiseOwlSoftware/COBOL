      *>--- conformance-case
      *> id: strong14_formal_parameters_control
      *> rules: [SR-14.2.2-1, 2014-SR-14.2.2-1, 2002-SR-14.1.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of strong14-formal-not-in-linkage, -formal-repeated
      *> and -formal-redefines: both formal parameters are level 01
      *> entries of the linkage section, two different words, and neither
      *> entry has a REDEFINES clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FPCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       01 V PIC X(4) VALUE "EFGH".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14FPCS" AS NESTED USING W V
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FPCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC X(4) VALUE "WORK".
       LINKAGE SECTION.
       01 L PIC X(4).
       01 L2 REDEFINES L PIC X(4).
       01 M PIC X(4).
       PROCEDURE DIVISION USING L M.
       SUB-P.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14FPCS.
       END PROGRAM S14FPCM.
