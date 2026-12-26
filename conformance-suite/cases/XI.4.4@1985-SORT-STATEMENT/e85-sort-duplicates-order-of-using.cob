      *>--- conformance-case
      *> id: e85-sort-duplicates-order-of-using
      *> rules: [1985-GR-XI.4.4.4-3, 1985-GR-XI.4.4.4-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR3a: with the DUPLICATES phrase the order of
      *> records with equal keys is "The order of the associated input
      *> files as specified in the SORT statement. Within a given input
      *> file the order is that in which the records are accessed from
      *> that file." The USING phrase names F2 before F1. Files in the
      *> order of their SELECT entries, or of the records' numbers, put
      *> A2 before A4 and B1 before B5. The second SORT has a
      *> DESCENDING key: B comes before A, and the records with equal
      *> keys keep the same order. A compiler that sorts upward and
      *> turns the result round shows B3 first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85C35.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85C35A.DAT".
           SELECT F2 ASSIGN TO "E85C35B.DAT".
           SELECT G ASSIGN TO "E85C35G.DAT".
           SELECT SF ASSIGN TO "E85C35W.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(2).
       FD  F2.
       01  R2 PIC X(2).
       FD  G.
       01  G-R PIC X(2).
       SD  SF.
       01  S-R.
           05 S-K PIC X.
           05 S-V PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1 F2.
           MOVE "B1" TO R1.
           WRITE R1.
           MOVE "A2" TO R1.
           WRITE R1.
           MOVE "B3" TO R1.
           WRITE R1.
           MOVE "A4" TO R2.
           WRITE R2.
           MOVE "B5" TO R2.
           WRITE R2.
           MOVE "A6" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           SORT SF ON ASCENDING KEY S-K
               WITH DUPLICATES IN ORDER
               USING F2 F1
               GIVING G.
           OPEN INPUT G.
           PERFORM P2 6 TIMES.
           CLOSE G.
           SORT SF ON DESCENDING KEY S-K
               WITH DUPLICATES IN ORDER
               USING F2 F1
               GIVING G.
           DISPLAY "DESCENDING".
           OPEN INPUT G.
           PERFORM P2 6 TIMES.
           CLOSE G.
           STOP RUN.
       P2.
           READ G AT END DISPLAY "EARLY END".
           DISPLAY G-R.
