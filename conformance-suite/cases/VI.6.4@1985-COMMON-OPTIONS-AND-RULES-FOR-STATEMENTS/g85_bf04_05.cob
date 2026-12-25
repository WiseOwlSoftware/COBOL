      *>--- conformance-case
      *> id: g85_bf04_05
      *> rules: [1985-GR-VI.6.4.3-4, 2014-GR-14.7.5-4,
      *>    2002-GR-14.6.5-4, GR-14.7.6-4, GR-14.7.6-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3 GR4 - ADD and SUBTRACT CORRESPONDING ignore
      *> REDEFINES, RENAMES, OCCURS and USAGE INDEX subordinates
      * G1's subordinates C (REDEFINES), D (OCCURS), H/K (REDEFINES and
      * its subordinate), M/P (OCCURS and its subordinate), X1 (USAGE IS
      * INDEX) and the level-66 S (RENAMES) are "ignored, as well as
      * those data items subordinate to" them; A, E/F and T pair with
      * G2's (VI.6.4.3 GR1, GR2) and are added (VI.6.6.4 GR3). So ADD
      * gives A=1+100=101, F=3+100=103, T=4+100=104 and leaves C, D, K,
      * P, X1 and S at 100; SUBTRACT CORRESPONDING takes the same three
      * back to 100 and again leaves the ignored items alone. An
      * implementation that paired any ignored item answers other than
      * 100 for it (C 102, D 105, K 103, P 106, S 101).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0405.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
           05 A PIC 9(3) VALUE 1.
           05 B PIC 9(3) VALUE 2.
           05 C REDEFINES B PIC 9(3).
           05 D PIC 9(3) OCCURS 2 TIMES.
           05 E.
               10 F PIC 9(3) VALUE 3.
           05 H REDEFINES E.
               10 K PIC 9(3).
           05 M OCCURS 2 TIMES.
               10 P PIC 9(3).
           05 X1 USAGE IS INDEX.
           05 T PIC 9(3) VALUE 4.
       66 S RENAMES A OF G1.
       01 G2.
           05 A PIC 9(3) VALUE 100.
           05 C PIC 9(3) VALUE 100.
           05 D PIC 9(3) VALUE 100.
           05 E.
               10 F PIC 9(3) VALUE 100.
           05 H.
               10 K PIC 9(3) VALUE 100.
           05 M.
               10 P PIC 9(3) VALUE 100.
           05 X1 PIC 9(3) VALUE 100.
           05 S PIC 9(3) VALUE 100.
           05 T PIC 9(3) VALUE 100.
       01  A-E1 PIC ZZ9.
       01  C-E1 PIC ZZ9.
       01  D-E1 PIC ZZ9.
       01  F-E1 PIC ZZ9.
       01  K-E1 PIC ZZ9.
       01  P-E1 PIC ZZ9.
       01  X1-E1 PIC ZZ9.
       01  S-E1 PIC ZZ9.
       01  T-E1 PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO D OF G1 (1) D OF G1 (2).
           MOVE 6 TO P OF G1 (1) P OF G1 (2).
           ADD CORRESPONDING G1 TO G2.
           MOVE A OF G2 TO A-E1
           MOVE C OF G2 TO C-E1
           MOVE D OF G2 TO D-E1
           MOVE F OF G2 TO F-E1
           MOVE K OF G2 TO K-E1
           DISPLAY "ADD A=" A-E1 " C=" C-E1 " D=" D-E1
               " F=" F-E1 " K=" K-E1.
           MOVE P OF G2 TO P-E1
           MOVE X1 OF G2 TO X1-E1
           MOVE S OF G2 TO S-E1
           MOVE T OF G2 TO T-E1
           DISPLAY "ADD P=" P-E1 " X1=" X1-E1 " S=" S-E1
               " T=" T-E1.
           SUBTRACT CORRESPONDING G1 FROM G2.
           MOVE A OF G2 TO A-E1
           MOVE C OF G2 TO C-E1
           MOVE D OF G2 TO D-E1
           MOVE F OF G2 TO F-E1
           MOVE K OF G2 TO K-E1
           DISPLAY "SUB A=" A-E1 " C=" C-E1 " D=" D-E1
               " F=" F-E1 " K=" K-E1.
           MOVE P OF G2 TO P-E1
           MOVE X1 OF G2 TO X1-E1
           MOVE S OF G2 TO S-E1
           MOVE T OF G2 TO T-E1
           DISPLAY "SUB P=" P-E1 " X1=" X1-E1 " S=" S-E1
               " T=" T-E1.
           STOP RUN.
