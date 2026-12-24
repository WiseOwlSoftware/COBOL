      *>--- conformance-case
      *> id: 2002-SR-12_2_5_2-3
      *> rules: [2002-SR-12.2.5.2-3]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.2 SR3: "Locale-name-1 and locale-name-2 shall be
      *> locale names defined in the SPECIAL-NAMES paragraph."
      *> LOC-1 and LOC-2 are defined there and stand in the two places
      *> of the CHARACTER CLASSIFICATION clause: the first program
      *> writes both, the second the first of them after FOR
      *> ALPHANUMERIC. The harness promises that the two locales map
      *> the basic letters differently, so the upper-case letters of
      *> the one program are not those of the other. The letters are
      *> the locales' and are not shown. A program refused, or a
      *> clause that is ignored, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CHARACTER CLASSIFICATION IS LOC-1 LOC-2.
       SPECIAL-NAMES.
           LOCALE LOC-1 IS SUITE-LOCALE
           LOCALE LOC-2 IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LETTERS PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01 A PIC X(80).
       01 B PIC X(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (LETTERS) TO A
           CALL "OCLOCB" USING LETTERS B
           IF A = B DISPLAY "ONE CLASSIFICATION"
           ELSE DISPLAY "TWO CLASSIFICATIONS" END-IF
           STOP RUN.
       END PROGRAM OCLOC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCLOCB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CHARACTER CLASSIFICATION FOR ALPHANUMERIC IS LOC-2.
       SPECIAL-NAMES.
           LOCALE LOC-2 IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LETTERS PIC X(26).
       01 B PIC X(80).
       PROCEDURE DIVISION USING LETTERS B.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (LETTERS) TO B
           GOBACK.
       END PROGRAM OCLOCB.
