      *>--- conformance-case
      *> id: suite14-cancel-boolean-literal
      *> rules: [2002-SR-14.8.5.2-2, 2014-SR-14.9.5.2-2,
      *>    SR-14.9.5.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_cancel_literal_class_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.5.2 SR2 (§2002:14.8.5.2 SR2, §2023:14.9.5.3 SR2):
      *> "Literal-1 shall be an alphanumeric or national literal"
      *> Literal-1 is a boolean literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9C97892.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W14CANS"
<<         CANCEL B"101"
           CALL "W14CANS"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W14CANS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       SUB-P.
           ADD 1 TO N
           MOVE N TO E
           DISPLAY "CALL" E
           GOBACK.
       END PROGRAM W14CANS.
       END PROGRAM W9C97892.
