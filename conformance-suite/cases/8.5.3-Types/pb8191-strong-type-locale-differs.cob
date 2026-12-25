      *>--- conformance-case
      *> id: pb8191-strong-type-locale-differs
      *> rules: [GR-8.5.3.1-p7, 2014-GR-8.5.3-p7, 2002-GR-8.5.3-p7,
      *>    SR-14.8.2.2-p2, 2014-SR-14.8.1.1-p2, 2002-SR-14.7.1.1-p2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "Both type
      *>    declarations and the CALL are in the source text"}
      *> control: one_locale_specification_in_two_declarations
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 p7 (§2014:8.5.3, §2002:8.5.3): locale
      *> specifications of two PICTURE clauses match only if "both
      *> specify the same SIZE phrase in the LOCALE phrase of the
      *> PICTURE clause, and both specify the LOCALE phrase without a
      *> locale-name or both specify the LOCALE phrase with the same
      *> external identification". A strongly-typed argument and its
      *> formal parameter "shall be of the same type" (§2023:14.8.2.2,
      *> §2014:14.8.1.1, §2002:14.7.1.1).
      *> The external identification of LB of the prototype and that of
      *> LA of the calling program are two locales.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCT3S IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LB IS SUITE-LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  F PIC +$9(5).99 LOCALE LB SIZE 16.
           05  G PIC X(3).
       01  L TYPE T.
       PROCEDURE DIVISION USING L.
       END PROGRAM LOCT3S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCT3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS SUITE-LOCALE-2.
       REPOSITORY.
           PROGRAM LOCT3S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  F PIC +$9(5).99 LOCALE LA SIZE 16.
           05  G PIC X(3).
       01  A TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO G OF A
<<         CALL LOCT3S USING A
           DISPLAY G OF A
           STOP RUN.
       END PROGRAM LOCT3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCT3S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LB IS SUITE-LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  F PIC +$9(5).99 LOCALE LB SIZE 16.
           05  G PIC X(3).
       01  L TYPE T.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY G OF L
           MOVE "XYZ" TO G OF L
           GOBACK.
       END PROGRAM LOCT3S.
