      *>--- conformance-case
      *> id: sort-record-larger-than-record-contains-85-control
      *> rules: [1985-GR-XI.3.2.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of sort-record-larger-than-record-contains-85: the
      *> same program with a record of 4 character positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDRECOVC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SDRECOVC.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SF
           RECORD CONTAINS 4 CHARACTERS.
       01  S-REC.
           05  S-K PIC 9.
           05  S-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE "2BBB" TO S-REC.
           RELEASE S-REC.
           MOVE "1AAA" TO S-REC.
           RELEASE S-REC.
       OUT-S SECTION.
       OUT-P.
           RETURN SF AT END DISPLAY "NO RECORD".
           DISPLAY S-REC.
           RETURN SF AT END DISPLAY "NO RECORD".
           DISPLAY S-REC.
