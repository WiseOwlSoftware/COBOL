      *>--- conformance-case
      *> id: type_locale_phrase_in_both_declarations
      *> rules: [GR-8.5.3.1-p7, 2014-GR-8.5.3-p7, 2002-GR-8.5.3-p7]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 p7 (§2014:8.5.3, §2002:8.5.3): both LOCALE
      *> phrases have the same SIZE phrase and no locale-name, so the
      *> locale specifications match, the two T are equivalent and the
      *> called program takes and stores G. The control of
      *> type-locale-phrase-in-the-argument-only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCBOTHS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  F PIC +$9(5).99 LOCALE SIZE 10.
           05  G PIC X(3).
       01  L TYPE T.
       PROCEDURE DIVISION USING L.
       END PROGRAM LOCBOTHS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCBOTH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM LOCBOTHS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF STRONG.
           05  F PIC +$9(5).99 LOCALE SIZE 10.
           05  G PIC X(3).
       01  A TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO G OF A
           CALL LOCBOTHS USING A
           DISPLAY G OF A
           STOP RUN.
       END PROGRAM LOCBOTH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCBOTHS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  T TYPEDEF STRONG.
           05  F PIC +$9(5).99 LOCALE SIZE 10.
           05  G PIC X(3).
       01  L TYPE T.
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY G OF L
           MOVE "XYZ" TO G OF L
           GOBACK.
       END PROGRAM LOCBOTHS.
