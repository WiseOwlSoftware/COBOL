      *>--- conformance-case
      *> id: contained-program-names-local-condition-name-85-control
      *> rules: [1985-SR-X.1.3.8.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of contained-program-names-local-condition-name-85:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCCOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "XLCCO.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-A PIC X(5) VALUE "OUTER".
           88  W-A-ON VALUE "OUTER".
       PROCEDURE DIVISION.
       P-1.
           CALL "XLCCI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCCI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "XLCCI.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FB.
       01  BREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-B PIC X(5) VALUE "INNER".
           88  W-B-ON VALUE "INNER".
       PROCEDURE DIVISION.
       I-1.
           IF W-B-ON MOVE "INNER" TO W-B.
           DISPLAY W-B.
           EXIT PROGRAM.
       END PROGRAM XLCCI.
       END PROGRAM XLCCOC.
