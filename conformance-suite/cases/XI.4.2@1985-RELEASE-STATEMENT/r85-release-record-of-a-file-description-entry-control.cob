      *>--- conformance-case
      *> id: r85-release-record-of-a-file-description-entry-control
      *> rules: [1985-SR-XI.4.2.3-1, 1985-SR-XI.4.2.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-release-record-of-a-file-description-entry:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7G05C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "R7ESRB1".
           SELECT S2 ASSIGN TO "R7ESRB2".
           SELECT F ASSIGN TO "R7ESRB3".
       DATA DIVISION.
       FILE SECTION.
       SD  S1.
       01  S1-REC PIC X(4).
       SD  S2.
       01  S2-REC PIC X(4).
       FD  F.
       01  F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       P1.
           SORT S1 ASCENDING KEY S1-REC
               INPUT PROCEDURE IS IN-1
               OUTPUT PROCEDURE IS OUT-1.
           SORT S2 ASCENDING KEY S2-REC
               INPUT PROCEDURE IS IN-2
               OUTPUT PROCEDURE IS OUT-2.
           DISPLAY "DONE".
           STOP RUN.
       IN-1 SECTION.
       P1.
           MOVE "ONE" TO S1-REC.
           MOVE "TWO" TO S2-REC.
           RELEASE S1-REC OF S1.
       OUT-1 SECTION.
       P1.
           RETURN S1 AT END DISPLAY "NONE".
       IN-2 SECTION.
       P1.
           MOVE "TWO" TO S2-REC.
           RELEASE S2-REC.
       OUT-2 SECTION.
       P1.
           RETURN S2 AT END DISPLAY "NONE".
