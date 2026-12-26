      *>--- conformance-case
      *> id: type-locale-phrase-in-the-argument-only
      *> rules: [GR-8.5.3.1-p7, 2014-GR-8.5.3-p7, 2002-GR-8.5.3-p7]
      *> flag: {kind: syntax, at: {from: 2002}, why: "Both type
      *>    declarations and the CALL are in the source text"}
      *> control: type_locale_phrase_in_both_declarations
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 p7 (§2014:8.5.3, §2002:8.5.3): locale
      *> specifications of two PICTURE clauses match only if "both
      *> specify the same SIZE phrase in the LOCALE phrase of the
      *> PICTURE clause", and both specify the LOCALE phrase. F of the
      *> argument has the phrase; F of the formal parameter has the same
      *> character string, of 10 characters as SIZE 10 says, and no
      *> LOCALE phrase. The two T are not equivalent, so the argument is
      *> not of the type of the parameter (§2023:14.8.2.2,
      *> §2014:14.8.1.1, §2002:14.7.1.1).
      *> Fails if locale specifications are compared only when both
      *> PICTURE clauses have one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCONES IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  F PIC +$9(5).99.
           05  G PIC X(3).
       01  L TYPE T.
       PROCEDURE DIVISION USING L.
       END PROGRAM LOCONES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM LOCONES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  F PIC +$9(5).99 LOCALE SIZE 10.
           05  G PIC X(3).
       01  A TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO G OF A
<<         CALL LOCONES USING A
           DISPLAY G OF A
           STOP RUN.
       END PROGRAM LOCONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCONES.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  F PIC +$9(5).99.
           05  G PIC X(3).
       01  L TYPE T.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY G OF L
           MOVE "XYZ" TO G OF L
           GOBACK.
       END PROGRAM LOCONES.
