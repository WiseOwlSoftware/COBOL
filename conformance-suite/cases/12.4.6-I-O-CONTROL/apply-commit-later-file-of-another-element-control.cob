      *>--- conformance-case
      *> id: apply-commit-later-file-of-another-element-control
      *> rules: [SR-12.4.6.3.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> The control of apply-commit-later-file-of-another-element:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACLK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTER-F ASSIGN TO "m420aclo.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  OUTER-F.
       01  OUTER-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACLIK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INNER-F ASSIGN TO "m420acli.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           APPLY COMMIT ON INNER-F.
       DATA DIVISION.
       FILE SECTION.
       FD  INNER-F.
       01  INNER-REC PIC X(10).
       PROCEDURE DIVISION.
       SUB-P.
           GOBACK.
       END PROGRAM M420ACLIK.
       END PROGRAM M420ACLK.
