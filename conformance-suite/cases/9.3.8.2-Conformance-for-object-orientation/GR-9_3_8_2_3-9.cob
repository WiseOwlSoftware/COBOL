      *>--- conformance-case
      *> id: GR-9_3_8_2_3-9
      *> rules: [GR-9.3.8.2.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.3.8.2.3 GR9 (Conformance for object orientation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text, §2023:11.8.3
      *> SR2) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. EXI.
       END INTERFACE EXI.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE EXI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION RAISING EXI.
       END METHOD M.
       END INTERFACE I2.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I2
           INTERFACE EXI.
       IDENTIFICATION DIVISION.
       OBJECT.
           IMPLEMENTS I2.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION RAISING EXI.
           DISPLAY "IN M"
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS C1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1
           INTERFACE I2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R2 USAGE OBJECT REFERENCE I2.
       PROCEDURE DIVISION.
           INVOKE C1 "NEW" RETURNING R2
           INVOKE R2 "M"
           DISPLAY "CONFORMS"
           STOP RUN.
       END PROGRAM MAINP.
