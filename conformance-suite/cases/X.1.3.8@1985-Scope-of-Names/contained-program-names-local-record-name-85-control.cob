      *>--- conformance-case
      *> id: contained-program-names-local-record-name-85-control
      *> rules: [1985-SR-X.1.3.8.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of contained-program-names-local-record-name-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCROC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "XLCRO.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-A PIC X(5) VALUE "OUTER".
           88  W-A-ON VALUE "OUTER".
       PROCEDURE DIVISION.
       P-1.
           CALL "XLCRI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCRI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "XLCRI.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FB.
       01  BREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-B PIC X(5) VALUE "INNER".
           88  W-B-ON VALUE "INNER".
       PROCEDURE DIVISION.
       I-1.
           OPEN OUTPUT FB.
           MOVE "INNER" TO BREC.
           CLOSE FB.
           DISPLAY W-B.
           EXIT PROGRAM.
       END PROGRAM XLCRI.
       END PROGRAM XLCROC.
