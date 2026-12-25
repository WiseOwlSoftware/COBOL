      *>--- conformance-case
      *> id: write-from-relative-refusal-control-85
      *> rules: [1985-SR-VIII.4.9.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused FROM operands of
      *> §1985:VIII.4.9.3 SR1: another item of working storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5W1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C5W1F.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
          05 F-K PIC X(10).
       01 F-REC-2 PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           WRITE F-REC FROM W10
               INVALID KEY CONTINUE
           END-WRITE.
           CLOSE F.
           DISPLAY "OK".
           STOP RUN.
