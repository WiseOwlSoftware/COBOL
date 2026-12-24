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
      *> writes both, the second one name after FOR ALPHANUMERIC and
      *> the other after FOR NATIONAL. The harness promises that the two locales map
      *> the basic letters differently, so the upper-case letters of
      *> the one program are not those of the other, of each class. The
      *> letters are the locales' and are not shown. The refusal of a
      *> name defined nowhere is 2002-SR-12_2_5_2-3-2.
      *> Fails if a clause of the names is refused, if both programs
      *> ignore it, or if the first program has one name for both
      *> places. A second name that is ignored is not seen where LOC-2
      *> maps the letters as the national character set does.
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
       01 N-LETTERS PIC N(26) VALUE N"abcdefghijklmnopqrstuvwxyz".
       01 NA PIC N(80).
       01 NB PIC N(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (LETTERS) TO A
           MOVE FUNCTION UPPER-CASE (N-LETTERS) TO NA
           CALL "OCLOCB" USING LETTERS B N-LETTERS NB
           IF A = B DISPLAY "ONE CLASSIFICATION"
           ELSE DISPLAY "TWO CLASSIFICATIONS" END-IF
           IF NA = NB DISPLAY "ONE NATIONAL CLASSIFICATION"
           ELSE DISPLAY "TWO NATIONAL CLASSIFICATIONS" END-IF
           IF NA = A DISPLAY "ONE NAME FOR BOTH PLACES"
           ELSE DISPLAY "A NAME FOR EACH PLACE" END-IF
           STOP RUN.
       END PROGRAM OCLOC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCLOCB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CHARACTER CLASSIFICATION FOR ALPHANUMERIC IS LOC-2
               FOR NATIONAL IS LOC-1.
       SPECIAL-NAMES.
           LOCALE LOC-1 IS SUITE-LOCALE
           LOCALE LOC-2 IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LETTERS PIC X(26).
       01 B PIC X(80).
       01 N-LETTERS PIC N(26).
       01 NB PIC N(80).
       PROCEDURE DIVISION USING LETTERS B N-LETTERS NB.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (LETTERS) TO B
           MOVE FUNCTION UPPER-CASE (N-LETTERS) TO NB
           GOBACK.
       END PROGRAM OCLOCB.
