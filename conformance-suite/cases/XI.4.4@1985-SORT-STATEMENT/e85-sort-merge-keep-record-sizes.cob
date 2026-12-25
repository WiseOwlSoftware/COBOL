      *>--- conformance-case
      *> id: e85-sort-merge-keep-record-sizes
      *> rules: [1985-GR-XI.4.1.4-7, 1985-GR-XI.4.1.4-11,
      *>     1985-GR-XI.4.4.4-9, 1985-GR-XI.4.4.4-12, 1985-GR-XI.4.4.4-1, 1985-GR-XI.4.4.4-13,
      *>    1985-GR-XI.4.1.4-2, 1985-GR-XI.4.1.4-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR9b and GR12b, §1985:XI.4.1.4 GR7b and GR11b:
      *> a record keeps "the size of that record when it was read",
      *> "regardless of the content of the data item referenced by the
      *> DEPENDING ON phrase" of the sort-merge file and of the GIVING
      *> file. Those items hold 6 before the SORT and before the MERGE;
      *> the records have 2, 3 and 5 characters and have them in the
      *> GIVING file. The input files and the GIVING file are closed by
      *> the statement (GR9c, GR7c, GR12c, GR11c), so the OPEN INPUT of
      *> each after it succeeds. A compiler that takes the size from
      *> the items gives 06.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85C30.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85C30A.DAT".
           SELECT F2 ASSIGN TO "E85C30B.DAT".
           SELECT G ASSIGN TO "E85C30G.DAT"
               FILE STATUS IS ST.
           SELECT SF ASSIGN TO "E85C30W.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
               RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
               DEPENDING ON L1.
       01  R1 PIC X(6).
       FD  F2
               RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
               DEPENDING ON L2.
       01  R2 PIC X(6).
       FD  G
               RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
               DEPENDING ON LG.
       01  G-R PIC X(6).
       SD  SF
               RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
               DEPENDING ON LS.
       01  S-R.
           05 S-K PIC X.
           05 S-V PIC X(5).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  L1 PIC 99.
       01  L2 PIC 99.
       01  LG PIC 99.
       01  LS PIC 99.
       01  L-X PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1 F2.
           MOVE 5 TO L1.
           MOVE "C1234" TO R1.
           WRITE R1.
           MOVE 2 TO L1.
           MOVE "A1" TO R1.
           WRITE R1.
           MOVE 3 TO L2.
           MOVE "B12" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           MOVE 6 TO LS.
           MOVE 6 TO LG.
           SORT SF ON ASCENDING KEY S-K
               USING F1 F2
               GIVING G.
           DISPLAY "SORTED".
           PERFORM SHOW-G.
           OPEN INPUT F1 F2.
           READ F1 AT END DISPLAY "EARLY END".
           DISPLAY "F1 FIRST " R1 (1:5).
           CLOSE F1 F2.
           OPEN OUTPUT F1.
           MOVE 2 TO L1.
           MOVE "A1" TO R1.
           WRITE R1.
           MOVE 5 TO L1.
           MOVE "C1234" TO R1.
           WRITE R1.
           CLOSE F1.
           MOVE 6 TO LS.
           MOVE 6 TO LG.
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
               GIVING G.
           DISPLAY "MERGED".
           PERFORM SHOW-G.
           OPEN INPUT F1 F2.
           READ F2 AT END DISPLAY "EARLY END".
           DISPLAY "F2 FIRST " R2 (1:3).
           CLOSE F1 F2.
           STOP RUN.
       SHOW-G.
           OPEN INPUT G.
           DISPLAY "OPEN " ST.
           PERFORM SHOW-R 3 TIMES.
           READ G
               AT END DISPLAY "END"
               NOT AT END DISPLAY "MORE " G-R.
           CLOSE G.
       SHOW-R.
           READ G AT END DISPLAY "EARLY END".
           MOVE LG TO L-X.
           DISPLAY L-X " " G-R (1:LG).
