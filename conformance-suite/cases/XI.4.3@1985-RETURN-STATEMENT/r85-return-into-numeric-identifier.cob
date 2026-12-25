      *>--- conformance-case
      *> id: r85-return-into-numeric-identifier
      *> rules: [1985-GR-XI.4.3.4-5]
      *> flag: {kind: syntax, at: [85], why: "the descriptions of the
      *>    records and of identifier-1 are in the program", conflict:
      *>    "the RETURN statement with the INTO phrase and the data item
      *>    W"}
      *> control: r85-return-into-numeric-identifier-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.3.4 GR5: "The INTO phrase may be specified in a
      *> RETURN statement: a. If only one record description is
      *> subordinate to the sort-merge file description entry, or b. If
      *> all record-names associated with file-name-1 and the data item
      *> referenced by identifier-1 describe a group item or an
      *> elementary alphanumeric item." SF has two records, a group item
      *> and an elementary alphanumeric item, and W, identifier-1, is an
      *> elementary numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7G08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "R7ERIN".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-R.
           05  S-K PIC X.
           05  S-V PIC X(3).
       01  S-N PIC X(4).
       WORKING-STORAGE SECTION.
<<     01  W PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       P1.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       IN-S SECTION.
       P1.
           MOVE "1234" TO S-R.
           RELEASE S-R.
       OUT-S SECTION.
       P1.
<<         RETURN SF INTO W AT END DISPLAY "EARLY END".
           DISPLAY "(" W ")".
