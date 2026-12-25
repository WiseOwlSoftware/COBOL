      *>--- conformance-case
      *> id: suite02_locale_clause_without_is
      *> rules: [FMT-12.3.7.2, 2014-FMT-12.3.6.1, 2002-FMT-12.2.6.1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.2 (§2014:12.3.6.1 and §2002:12.2.6.1 the same for
      *> the two clauses): IS is an optional word of the LOCALE clause
      *> and of the ALPHABET clause, and the locale-name of the
      *> ALPHABET clause's LOCALE phrase may be left out. So the word
      *> LOCALE after an alphabet's LOCALE, or after its last literal,
      *> opens the next clause (§2023:8.9: the word is reserved and
      *> names no locale).
      *> The harness promises that SUITE-LOCALE and SUITE-OTHER-LC-TIME
      *> write a date in different ways: L1 and L2 of each program are
      *> the two locales. The alphabet of R7BLO2 orders Z, Y, X. Fails
      *> if a LOCALE clause is taken into the ALPHABET clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BLO1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 LOCALE
           LOCALE L1 SUITE-LOCALE
           LOCALE L2 SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D1 PIC X(40).
       01  D2 PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE ("20021231" L1) TO D1
           MOVE FUNCTION LOCALE-DATE ("20021231" L2) TO D2
           IF D1 = D2 DISPLAY "ONE LOCALE"
           ELSE DISPLAY "TWO LOCALES" END-IF
           CALL "R7BLO2" USING D1 D2
           STOP RUN.
       END PROGRAM R7BLO1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BLO2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A2 "ZYX"
           LOCALE L1 SUITE-LOCALE
           LOCALE L2 SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 3.
       01  D1 PIC X(40).
       01  D2 PIC X(40).
       LINKAGE SECTION.
       01  P1 PIC X(40).
       01  P2 PIC X(40).
       PROCEDURE DIVISION USING P1 P2.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE ("20021231" L1) TO D1
           MOVE FUNCTION LOCALE-DATE ("20021231" L2) TO D2
           IF D1 = P1 AND D2 = P2 DISPLAY "THE SAME LOCALES"
           ELSE DISPLAY "OTHER LOCALES" END-IF
           MOVE "X" TO E (1)
           MOVE "Z" TO E (2)
           MOVE "Y" TO E (3)
           SORT E ON ASCENDING KEY E COLLATING SEQUENCE IS A2
           DISPLAY T
           GOBACK.
       END PROGRAM R7BLO2.
