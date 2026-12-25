      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8_2-p1-control
      *> rules: [1985-SR-X.1.3.8.2-p1, 1985-SR-X.1.3.3-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_1_3_8_2-p1: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCDOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "XLCDO.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-A PIC X(5) VALUE "OUTER".
           88  W-A-ON VALUE "OUTER".
       PROCEDURE DIVISION.
       P-1.
           CALL "XLCDI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLCDI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FB ASSIGN TO "XLCDI.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FB.
       01  BREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-B PIC X(5) VALUE "INNER".
           88  W-B-ON VALUE "INNER".
       PROCEDURE DIVISION.
       I-1.
           MOVE "INNER" TO W-B.
           DISPLAY W-B.
           EXIT PROGRAM.
       END PROGRAM XLCDI.
       END PROGRAM XLCDOC.
