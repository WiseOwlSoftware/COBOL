      *>--- conformance-case
      *> id: e85-merge-alphabetic-key-collating-order
      *> rules: [1985-GR-XI.4.1.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.4 GR5: the collating sequence "that applies to the
      *> comparison of the nonnumeric key data items" of a MERGE is,
      *> "First, the collating sequence established by the COLLATING
      *> SEQUENCE phrase, if specified, in that MERGE statement",
      *> "Second, the collating sequence established as the program
      *> collating sequence."
      *> The key is alphabetic (PIC A), a nonnumeric item. The program
      *> collating sequence is C, B, A. The first MERGE has no phrase:
      *> files (C, A) and (B) give C, B, A; a native sequence gives B
      *> first. The second names the alphabet B, C, A: files (B, A) and
      *> (C) give B, C, A; the program collating sequence gives C
      *> first, a native one B, A, C.
      *> Fails if the sequence is applied to alphanumeric keys alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85MGALF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
               PROGRAM COLLATING SEQUENCE IS CBA-SEQ.
       SPECIAL-NAMES.
           ALPHABET CBA-SEQ IS "C" "B" "A"
           ALPHABET BCA-SEQ IS "B" "C" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85MGAA.DAT".
           SELECT F2 ASSIGN TO "E85MGAB.DAT".
           SELECT SF ASSIGN TO "E85MGAW.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC A.
       FD  F2.
       01  R2 PIC A.
       SD  SF.
       01  S-R.
           05  S-K PIC A.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2.
           MOVE "C" TO R1.
           WRITE R1.
           MOVE "A" TO R1.
           WRITE R1.
           MOVE "B" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           DISPLAY "PROGRAM SEQUENCE".
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
               OUTPUT PROCEDURE IS OUT-S.
           OPEN OUTPUT F1 F2.
           MOVE "B" TO R1.
           WRITE R1.
           MOVE "A" TO R1.
           WRITE R1.
           MOVE "C" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           DISPLAY "SEQUENCE OF THE STATEMENT".
           MERGE SF ON ASCENDING KEY S-K
               COLLATING SEQUENCE IS BCA-SEQ
               USING F1 F2
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       OUT-S SECTION.
       O1.
           RETURN SF AT END GO TO O2.
           DISPLAY S-K.
           GO TO O1.
       O2.
           EXIT.
