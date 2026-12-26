      *>--- conformance-case
      *> id: merge_keys_not_in_the_order_of_the_record
      *> rules: [GR-14.9.24.4-3, 2014-GR-14.9.23.3-3,
      *>    2002-GR-14.8.23.3-3, 1985-GR-XI.4.1.4-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR3 (§2014:14.9.23.3 GR3, §2002:14.8.23.3 GR3,
      *> §1985:XI.4.1.4 GR3): "The data-names following the word KEY are
      *> listed from left to right in the MERGE statement in order of
      *> decreasing significance without regard to how they are divided
      *> into KEY phrases. The leftmost data-name is the major key".
      *> K1 is the first digit of the record and K2 the second. The
      *> statement lists K2, then K1, so K2 is the major key: F1 holds
      *> 21 and 22 and F2 holds 12, each in that order, and the merged
      *> order is 21 (K2 = 1), 12 and 22 (K2 = 2, K1 = 1 and 2).
      *> The second MERGE divides the keys into two KEY phrases,
      *> descending: F1 holds 22 and 21, F2 holds 12: 22, 12, 21.
      *> Fails if the keys are compared in the order of their positions
      *> in the record: 12 comes first, and last in the second MERGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGKORD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgkord1.dat".
           SELECT F2 ASSIGN TO "mrgkord2.dat".
           SELECT SF ASSIGN TO "mrgkord.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(2).
       FD  F2.
       01  R2 PIC X(2).
       SD  SF.
       01  S-R.
           05  K1 PIC 9.
           05  K2 PIC 9.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1 F2.
           MOVE "21" TO R1.
           WRITE R1.
           MOVE "22" TO R1.
           WRITE R1.
           MOVE "12" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           DISPLAY "ASCENDING".
           MERGE SF ON ASCENDING KEY K2 K1
               USING F1 F2
               OUTPUT PROCEDURE IS OUT-S.
           OPEN OUTPUT F1.
           MOVE "22" TO R1.
           WRITE R1.
           MOVE "21" TO R1.
           WRITE R1.
           CLOSE F1.
           DISPLAY "DESCENDING".
           MERGE SF ON DESCENDING KEY K2
               ON DESCENDING KEY K1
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
