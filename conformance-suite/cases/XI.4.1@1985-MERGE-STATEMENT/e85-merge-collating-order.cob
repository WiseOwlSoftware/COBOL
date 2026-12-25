      *>--- conformance-case
      *> id: e85-merge-collating-order
      *> rules: [1985-GR-XI.4.1.4-5, 1985-SR-XI.4.3.3-3,
      *>    1985-GR-XI.4.3.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.4 GR5: the collating sequence of a MERGE is,
      *> "First, the collating sequence established by the COLLATING
      *> SEQUENCE phrase, if specified, in that MERGE statement",
      *> "Second, the collating sequence established as the program
      *> collating sequence." The program collating sequence is Z, B,
      *> 1. The first MERGE has no phrase: files (Z, 1) and (B) give Z,
      *> B, 1; a native sequence gives B first. The second names the
      *> alphabet 1, B, Z: files (1, Z) and (B) give 1, B, Z; the
      *> program collating sequence gives B first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85C28.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
               PROGRAM COLLATING SEQUENCE IS DESC-SEQ.
       SPECIAL-NAMES.
           ALPHABET DESC-SEQ IS "Z" "B" "1"
           ALPHABET ASC-SEQ IS "1" "B" "Z".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85C28A.DAT".
           SELECT F2 ASSIGN TO "E85C28B.DAT".
           SELECT SF ASSIGN TO "E85C28W.DAT".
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
           OPEN OUTPUT F1 F2.
           MOVE "Z" TO R1.
           WRITE R1.
           MOVE "1" TO R1.
           WRITE R1.
           MOVE "B" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           DISPLAY "PROGRAM SEQUENCE".
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
               OUTPUT PROCEDURE IS OUT-S.
           OPEN OUTPUT F1.
           MOVE "1" TO R1.
           WRITE R1.
           MOVE "Z" TO R1.
           WRITE R1.
           CLOSE F1.
           DISPLAY "SEQUENCE OF THE STATEMENT".
           MERGE SF ON ASCENDING KEY S-K
               COLLATING SEQUENCE IS ASC-SEQ
               USING F1 F2
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       OUT-S SECTION.
       O1.
           RETURN SF AT END GO TO O2.
           DISPLAY S-R.
           GO TO O1.
       O2.
           EXIT.
