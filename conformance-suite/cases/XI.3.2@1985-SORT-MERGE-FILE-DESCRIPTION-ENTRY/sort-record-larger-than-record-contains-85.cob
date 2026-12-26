      *>--- conformance-case
      *> id: sort-record-larger-than-record-contains-85
      *> rules: [1985-GR-XI.3.2.4-2]
      *> flag: {kind: syntax, at: [85], conflict: "the RECORD clause,
      *>     whose integer-1 is 4, and the record description entry
      *>     S-REC, which has 6 character positions",
      *>     why: "the two entries of the source text show it"}
      *> control: sort-record-larger-than-record-contains-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.3.2.4 GR2: "The RECORD clause for the Sort-Merge
      *> module is the same as the RECORD clause for the Sequential I-O
      *> module." That clause, §1985:VII.3.8.3 SR1: "No record
      *> description entry for the file may specify a number of
      *> character positions greater than integer-1." Fails if only the
      *> record descriptions of an FD entry are compared with the
      *> RECORD clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDRECOV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SDRECOV.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD  SF
<<         RECORD CONTAINS 4 CHARACTERS.
<<     01  S-REC.
           05  S-K PIC 9.
           05  S-V PIC X(5).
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
