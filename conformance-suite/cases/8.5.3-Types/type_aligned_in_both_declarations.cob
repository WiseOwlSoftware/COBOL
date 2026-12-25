      *>--- conformance-case
      *> id: type_aligned_in_both_declarations
      *> rules: [GR-8.5.3.1-p6, SR-14.8.2.2-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.2: "If either the formal parameter or the
      *> corresponding argument is a strongly-typed group item, both
      *> shall be of the same type." §2023:8.5.3.1: in equivalent type
      *> declarations "Each pair of corresponding elementary items
      *> shall have the same ALIGNED, BLANK WHEN ZERO, DYNAMIC LENGTH,
      *> JUSTIFIED, PICTURE, SIGN, SYNCHRONIZED, and USAGE clauses".
      *> The editions before 2023 do not name ALIGNED. The two
      *> declarations of T have it for B, so they are one type, and the
      *> called program displays the values that the calling one moved.
      *> Control of type-aligned-clause-differs. Fails if the CALL is
      *> refused or the values are others.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYPAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  B PIC 1(8) USAGE BIT ALIGNED.
           05  X PIC X.
       01  R TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"10100000" TO B OF R
           MOVE "k" TO X OF R
           CALL "ETYPACS" AS NESTED USING R
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ETYPACS.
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
       END PROGRAM ETYPACS.
       END PROGRAM ETYPAC.
