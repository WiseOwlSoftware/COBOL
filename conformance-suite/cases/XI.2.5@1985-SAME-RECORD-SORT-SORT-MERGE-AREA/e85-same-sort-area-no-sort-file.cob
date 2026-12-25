      *>--- conformance-case
      *> id: e85-same-sort-area-no-sort-file
      *> rules: [1985-GR-XI.2.5.4-2]
      *> flag: {kind: syntax, at: [85], why: "the description entries of the files are in the program"}
      *> control: e85-same-sort-area-no-sort-file-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.4 GR2: "If the SAME SORT AREA or SAME SORT-MERGE
      *> AREA clause is used, at least one of the file-names must
      *> represent a sort or merge file." Both files named have a file
      *> description entry (FD). The line marked << is the violation;
      *> the control e85-same-sort-area-no-sort-file-control has a
      *> legal one there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85DBF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85DBFA.DAT".
           SELECT F2 ASSIGN TO "E85DBFB.DAT".
           SELECT SF ASSIGN TO "E85DBFW.DAT".
       I-O-CONTROL.
<<         SAME SORT AREA FOR F1 F2.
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
