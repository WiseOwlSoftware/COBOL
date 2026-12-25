      *>--- conformance-case
      *> id: r85-release-record-of-a-file-description-entry
      *> rules: [1985-SR-XI.4.2.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control:
      *>    r85-release-record-of-a-file-description-entry-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.2.3 SR1: "Record-name-1 must be the name of a logical
      *> record in a sort-merge file description entry and it may be
      *> qualified." F-REC is a logical record of the file description
      *> entry of F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7G05.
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
<<         RELEASE F-REC.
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
