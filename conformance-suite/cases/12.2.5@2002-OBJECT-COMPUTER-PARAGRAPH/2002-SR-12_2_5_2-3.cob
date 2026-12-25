      *>--- conformance-case
      *> id: 2002-SR-12_2_5_2-3
      *> rules: [2002-SR-12.2.5.2-3, 2002-FMT-12.2.6.1,
      *>    2002-FMT-12.2.5.1, 2014-FMT-12.3.5.1,
      *>    FMT-12.3.6.2, SR-12.3.6.3-3, 2014-SR-12.3.5.2-3,
      *>    GR-12.3.6.4-8, 2014-GR-12.3.5.3-8, 2002-GR-12.2.5.3-8,
      *>    GR-12.3.6.4-5, 2014-GR-12.3.5.3-5, 2002-GR-12.2.5.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.2 SR3: "Locale-name-1 and locale-name-2 shall be
      *> locale names defined in the SPECIAL-NAMES paragraph."
      *> LOC-1 and LOC-2 are defined there and stand in the two places
      *> of the CHARACTER CLASSIFICATION clause, in each order: OCLOCA
      *> has LOC-1 LOC-2 and OCLOCB has LOC-2 LOC-1; OCLOCC and OCLOCD
      *> have the same two pairs after FOR ALPHANUMERIC and FOR
      *> NATIONAL. The harness promises that the two locales map the
      *> basic letters differently, so the upper-case letters of the
      *> two orders are different in each class, and the two forms of
      *> one order give the same. Which letters they are is the
      *> locales' own and is not shown. The refusal of a name defined
      *> nowhere is 2002-SR-12_2_5_2-3-2.
      *> Fails if a clause of the names is refused, or if a name is
      *> ignored in either place of either form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LETTERS PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01 A PIC X(80).
       01 B PIC X(80).
       01 C PIC X(80).
       01 D PIC X(80).
       01 N-LETTERS PIC N(26) VALUE N"abcdefghijklmnopqrstuvwxyz".
       01 NA PIC N(80).
       01 NB PIC N(80).
       01 NC PIC N(80).
       01 ND PIC N(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "OCLOCA" USING LETTERS A N-LETTERS NA
           CALL "OCLOCB" USING LETTERS B N-LETTERS NB
           CALL "OCLOCC" USING LETTERS C N-LETTERS NC
           CALL "OCLOCD" USING LETTERS D N-LETTERS ND
           IF A = B DISPLAY "FIRST NAME IGNORED"
           ELSE DISPLAY "FIRST NAME" END-IF
           IF NA = NB DISPLAY "SECOND NAME IGNORED"
           ELSE DISPLAY "SECOND NAME" END-IF
           IF NA = A DISPLAY "ONE NAME FOR BOTH PLACES"
           ELSE DISPLAY "A NAME FOR EACH PLACE" END-IF
           IF C = A AND D = B DISPLAY "FOR ALPHANUMERIC"
           ELSE DISPLAY "FOR ALPHANUMERIC WRONG" END-IF
           IF NC = NA AND ND = NB DISPLAY "FOR NATIONAL"
           ELSE DISPLAY "FOR NATIONAL WRONG" END-IF
           STOP RUN.
       END PROGRAM OCLOC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCLOCA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CHARACTER CLASSIFICATION IS LOC-1 LOC-2.
       SPECIAL-NAMES.
           LOCALE LOC-1 IS SUITE-LOCALE
           LOCALE LOC-2 IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LETTERS PIC X(26).
       01 A PIC X(80).
       01 N-LETTERS PIC N(26).
       01 NA PIC N(80).
       PROCEDURE DIVISION USING LETTERS A N-LETTERS NA.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (LETTERS) TO A
           MOVE FUNCTION UPPER-CASE (N-LETTERS) TO NA
           GOBACK.
       END PROGRAM OCLOCA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCLOCB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CHARACTER CLASSIFICATION IS LOC-2 LOC-1.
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
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCLOCC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CHARACTER CLASSIFICATION FOR ALPHANUMERIC IS LOC-1
               FOR NATIONAL IS LOC-2.
       SPECIAL-NAMES.
           LOCALE LOC-1 IS SUITE-LOCALE
           LOCALE LOC-2 IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LETTERS PIC X(26).
       01 C PIC X(80).
       01 N-LETTERS PIC N(26).
       01 NC PIC N(80).
       PROCEDURE DIVISION USING LETTERS C N-LETTERS NC.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (LETTERS) TO C
           MOVE FUNCTION UPPER-CASE (N-LETTERS) TO NC
           GOBACK.
       END PROGRAM OCLOCC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCLOCD.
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
       01 D PIC X(80).
       01 N-LETTERS PIC N(26).
       01 ND PIC N(80).
       PROCEDURE DIVISION USING LETTERS D N-LETTERS ND.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (LETTERS) TO D
           MOVE FUNCTION UPPER-CASE (N-LETTERS) TO ND
           GOBACK.
       END PROGRAM OCLOCD.
