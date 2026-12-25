      *>--- conformance-case
      *> id: e85-return-into-numeric-record
      *> rules: [1985-GR-XI.4.3.4-5]
      *> flag: {kind: syntax, at: [85], why: "the record descriptions are in the program", conflict: "the RETURN statement with the INTO phrase and the record S-N"}
      *> control: e85-return-into-numeric-record-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.3.4 GR5: "The INTO phrase may be specified in a
      *> RETURN statement: a. If only one record description is
      *> subordinate to the sort-merge file description entry, or b. If
      *> all record-names associated with file-name-1 and the data item
      *> referenced by identifier-1 describe a group item or an
      *> elementary alphanumeric item." SF has two records, S-R and
      *> S-N. S-N is an elementary numeric item. The two lines marked
      *> << disagree; in the control
      *> e85-return-into-numeric-record-control, which marks the same
      *> places, they agree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85H4F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "E85H4FW.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-R.
           05 S-K PIC X.
           05 S-V PIC X(3).
<<     01  S-N PIC 9(4).
       WORKING-STORAGE SECTION.
       01  W PIC X(6).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       IN-S SECTION.
       I1.
           MOVE "1234" TO S-R.
           RELEASE S-R.
       OUT-S SECTION.
       O1.
<<         RETURN SF INTO W AT END DISPLAY "EARLY END".
           DISPLAY "(" W ")".
