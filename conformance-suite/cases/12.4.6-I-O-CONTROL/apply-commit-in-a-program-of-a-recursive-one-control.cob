      *>--- conformance-case
      *> id: apply-commit-in-a-program-of-a-recursive-one-control
      *> rules: [SR-12.4.6.3.3-5]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> The control of apply-commit-in-a-program-of-a-recursive-one:
      *> the same programs without the RECURSIVE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACRK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACRIK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "I".
       PROCEDURE DIVISION.
       SUB-P.
           GOBACK.
       END PROGRAM M420ACRIK.
       END PROGRAM M420ACRK.
