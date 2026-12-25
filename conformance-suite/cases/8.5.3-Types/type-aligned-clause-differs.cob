      *>--- conformance-case
      *> id: type-aligned-clause-differs
      *> rules: [GR-8.5.3.1-p6, SR-14.8.2.2-p2, GR-8.5.3.1-p1]
      *> flag: {kind: syntax, at: {from: 2023}, why: "Both type
      *>    declarations and the CALL are in the source text"}
      *> control: type_aligned_in_both_declarations
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.2: "If either the formal parameter or the
      *> corresponding argument is a strongly-typed group item, both
      *> shall be of the same type." §2023:8.5.3.1: in equivalent type
      *> declarations "Each pair of corresponding elementary items
      *> shall have the same ALIGNED, BLANK WHEN ZERO, DYNAMIC LENGTH,
      *> JUSTIFIED, PICTURE, SIGN, SYNCHRONIZED, and USAGE clauses".
      *> The editions before 2023 do not name ALIGNED. B is the first
      *> item of T, so it has the same position and length with ALIGNED
      *> and without it. On the marked line the two declarations of T
      *> differ in this alone: the ALIGNED clause of B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYPA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  B PIC 1(8) USAGE BIT.
           05  X PIC X.
       01  R TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"10100000" TO B OF R
           MOVE "k" TO X OF R
<<         CALL "ETYPAS" AS NESTED USING R
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYPAS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y PIC X(8).
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  B PIC 1(8) USAGE BIT ALIGNED.
           05  X PIC X.
       01  P TYPE T.
       PROCEDURE DIVISION USING P.
       MAIN-P.
           MOVE B OF P TO Y
           DISPLAY Y X OF P
           GOBACK.
       END PROGRAM ETYPAS.
       END PROGRAM ETYPA.
