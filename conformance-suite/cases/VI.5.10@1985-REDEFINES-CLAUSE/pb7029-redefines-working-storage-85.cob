      *>--- conformance-case
      *> id: pb7029-redefines-working-storage-85
      *> rules: [1985-SR-VI.5.10.3-1, 1985-SR-VI.5.10.3-2, 1985-SR-VI.5.10.3-6,
      *>    1985-SR-VI.5.10.3-9, 1985-SR-VI.5.10.3-3,
      *>    1985-SR-VI.5.10.3-4]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.10.3 SR1, the REDEFINES clause "must immediately follow the subject of the entry"; SR2,
      *> the level-numbers of data-name-2 and the subject "must be identical, but must not be 66 or 88";
      *> SR6, a data-name-2 with a level-number other than 01 holds at least as many character positions as
      *> the subject, while a level 01 data-name-2 that is not external has no such constraint; SR9, the
      *> entries giving the new description "must not contain any VALUE clauses, except in
      *> condition-name entries"; §1985:VI.5.10.4 GR1 and GR2, the redefinition covers the same storage,
      *> so either data-name references the same character positions. §1985:VI.5.10.2 shows the subject
      *> as data-name-1 or FILLER.
      *> R1 holds BIG "ABCDEFGH" and NUM-AREA 1234 (VALUE clauses on the original, as SR9 allows). SMALL
      *> (3 positions) redefines BIG (8): "ABC". An unnamed group FILLER redefines BIG with PART1 and PART2:
      *> "ABCD" and "EFGH". NUM-X redefines NUM-AREA as four characters "1234" and its condition-name
      *> NUM-X-1234 (a VALUE on a condition-name entry) holds. R2 and R3 are level 01 redefinitions of R1;
      *> R3 redefines R1 and names R1, not R2 (SR8); R2 reads all twelve positions "ABCDEFGH1234". Moving
      *> "ZZ" to SMALL (three positions, so "ZZ" and a space, §1985:IV.4.3.6 GR3) changes BIG's first
      *> three positions: BIG reads "ZZ DEFGH" (GR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  BIG PIC X(8) VALUE "ABCDEFGH".
           05  SMALL REDEFINES BIG PIC X(3).
           05  FILLER REDEFINES BIG.
               10  PART1 PIC X(4).
               10  PART2 PIC X(4).
           05  NUM-AREA PIC 9(4) VALUE 1234.
           05  NUM-X REDEFINES NUM-AREA PIC X(4).
               88  NUM-X-1234 VALUE "1234".
       01  R2 REDEFINES R1.
           05  R2-ALL PIC X(12).
       01  R3 REDEFINES R1 PIC X(12).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "SMALL=" SMALL.
           DISPLAY "PART1=" PART1 " PART2=" PART2.
           IF NUM-X-1234
               DISPLAY "NUM-X-1234 TRUE"
           ELSE
               DISPLAY "NUM-X-1234 FALSE".
           DISPLAY "R2=" R2-ALL.
           DISPLAY "R3=" R3.
           MOVE "ZZ" TO SMALL.
           DISPLAY "BIG=" BIG.
           STOP RUN.
