      *>--- conformance-case
      *> id: sort-records-of-one-name-are-internal-85
      *> rules: [1985-GR-X.1.3.4-p7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.4 p7: "or a sort-merge file description entry, as
      *> well as any data items described subordinate to the data
      *> description entries for such records, are always internal to
      *> the program describing the file-name"
      *> TSMA and TSMB, compiled separately, describe the same sort file
      *> SF with the record SREC. In its input procedure TSMA stores
      *> FIRST in SK and calls TSMB, which stores OTHER in the SK of its
      *> own SREC. TSMA then releases its record: FIRST.
      *> A compiler that keeps one record area for the name releases and
      *> shows OTHER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSMA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "TSMA.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SREC.
           05  SK PIC X(5).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       M-1.
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       IN-S SECTION.
       I-1.
           MOVE "FIRST" TO SK.
           CALL "TSMB".
           DISPLAY "A SK=" SK.
           RELEASE SREC.
       OUT-S SECTION.
       O-1.
           RETURN SF AT END DISPLAY "A END".
           DISPLAY "A RETURNED " SK.
       END PROGRAM TSMA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSMB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "TSMB.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SREC.
           05  SK PIC X(5).
       PROCEDURE DIVISION.
       P-1.
           MOVE "OTHER" TO SK.
           DISPLAY "B SK=" SK.
           EXIT PROGRAM.
       END PROGRAM TSMB.
