      *>--- conformance-case
      *> id: national_comparison_beside_an_alphanumeric_locale
      *> rules: [GR-8.8.4.2.9-p2, 2014-GR-8.8.4.1.1.8-p2,
      *>    2002-GR-8.8.4.1.1.8-p2]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.8 (§2014:8.8.4.1.1.8 and §2023:8.8.4.2.9 the
      *> same): "Locale-based comparison is used when the national
      *> program collating sequence in effect is locale based;
      *> otherwise, standard comparison is used."
      *> In both programs the alphanumeric program collating sequence
      *> is that of a locale and the national one is an alphabet of
      *> literals, "i" before "I" in the first and "I" before "i" in
      *> the second. The comparison of two national items is
      *> standard, so the results are the orders of the literals.
      *> Fails if one switch for the program, or the alphanumeric
      *> sequence, decides on the kind of comparison: the locale has
      *> one order of the two letters, so both programs give one
      *> result.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NCBALM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1 PIC X.
       01  R2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "NCBAL1" USING R1
           CALL "NCBAL2" USING R2
           DISPLAY R1 R2
           STOP RUN.
       END PROGRAM NCBALM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NCBAL1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASQ NSQ.
       SPECIAL-NAMES.
           ALPHABET ASQ IS LOCALE L1
           ALPHABET NSQ FOR NATIONAL IS N"iI"
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC N VALUE N"i".
       01  N2 PIC N VALUE N"I".
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-P.
           IF N1 < N2 MOVE "<" TO R
           ELSE MOVE ">" TO R END-IF
           GOBACK.
       END PROGRAM NCBAL1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NCBAL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ASQ NSQ.
       SPECIAL-NAMES.
           ALPHABET ASQ IS LOCALE L1
           ALPHABET NSQ FOR NATIONAL IS N"Ii"
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC N VALUE N"i".
       01  N2 PIC N VALUE N"I".
       LINKAGE SECTION.
       01  R PIC X.
       PROCEDURE DIVISION USING R.
       MAIN-P.
           IF N1 < N2 MOVE "<" TO R
           ELSE MOVE ">" TO R END-IF
           GOBACK.
       END PROGRAM NCBAL2.
