      *>--- conformance-case
      *> id: e85-same-sort-area-no-sort-file-control
      *> rules: [1985-GR-XI.2.5.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.4 GR2: "If the SAME SORT AREA or SAME SORT-MERGE
      *> AREA clause is used, at least one of the file-names must
      *> represent a sort or merge file." One of the files named has a
      *> sort-merge file description entry (SD), and the sort runs. The
      *> control of e85-same-sort-area-no-sort-file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85DBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85DBCA.DAT".
           SELECT F2 ASSIGN TO "E85DBCB.DAT".
           SELECT SF ASSIGN TO "E85DBCW.DAT".
       I-O-CONTROL.
           SAME SORT AREA FOR SF F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       FD  F2.
       01  R2 PIC X.
       SD  SF.
       01  S-R.
           05 S-K PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1.
           MOVE "2" TO R1.
           WRITE R1.
           MOVE "1" TO R1.
           WRITE R1.
           CLOSE F1.
           SORT SF ON ASCENDING KEY S-K
               USING F1
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       OUT-S SECTION.
       O1.
           RETURN SF AT END GO TO O2.
           DISPLAY S-K.
           GO TO O1.
       O2.
           EXIT.
