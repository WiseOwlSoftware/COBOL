      *>--- conformance-case
      *> id: strong14_character_classification_of_a_locale
      *> rules: [GR-14.6.6-2, 2014-GR-14.6.6-2, 2002-GR-14.5.6-2,
      *>    SR-8.8.4.4.3-3, 2014-SR-8.8.4.1.3.2-3, 2002-GR-12.2.5.3-7,
      *>    2014-GR-12.3.5.3-7, GR-12.3.6.4-7]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:14.6.6 GR2: "On activation of a runtime element, if the
      *> CHARACTER CLASSIFICATION clause is specified in the
      *> OBJECT-COMPUTER paragraph, category LC_CTYPE in the specified
      *> locale is used for character classification in the class test
      *> and the UPPER-CASE and LOWER-CASE intrinsic functions." The
      *> two locales map the basic letters in different ways, both to
      *> uppercase and to lowercase. S14CC1 and S14CC2 name one each;
      *> the main program names none. So the two results differ, and at
      *> least one holds a letter outside A to Z, a to z: it is of its
      *> case for the class test of the element that names its locale,
      *> and not for the main program's (§2023:8.8.4.4.4: A to Z, a to
      *> z and space). If the clause had no effect, the results would
      *> agree and be of A to Z alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U1 PIC X(60).
       01 L1 PIC X(60).
       01 U2 PIC X(60).
       01 L2 PIC X(60).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14CC1" USING U1 L1
           CALL "S14CC2" USING U2 L2
           IF U1 NOT = U2 DISPLAY "UPPER-CASE DIFFERS"
           ELSE DISPLAY "UPPER-CASE AGREES" END-IF
           IF L1 NOT = L2 DISPLAY "LOWER-CASE DIFFERS"
           ELSE DISPLAY "LOWER-CASE AGREES" END-IF
           IF U1 IS ALPHABETIC-UPPER AND U2 IS ALPHABETIC-UPPER
               DISPLAY "ONLY A TO Z"
           ELSE
               DISPLAY "A LETTER OUTSIDE A TO Z"
           END-IF
           IF L1 IS ALPHABETIC-LOWER AND L2 IS ALPHABETIC-LOWER
               DISPLAY "ONLY SMALL A TO Z"
           ELSE
               DISPLAY "A LETTER OUTSIDE SMALL A TO Z"
           END-IF
           IF U1 IS ALPHABETIC AND U2 IS ALPHABETIC
               DISPLAY "ONLY BASIC LETTERS"
           ELSE
               DISPLAY "A LETTER OUTSIDE THE BASIC LETTERS"
           END-IF
           STOP RUN.
       END PROGRAM S14CCM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CC1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS LOC.
       SPECIAL-NAMES.
           LOCALE LOC IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SMALL PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01 BIG PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       LINKAGE SECTION.
       01 U PIC X(60).
       01 L PIC X(60).
       PROCEDURE DIVISION USING U L.
       SUB-P.
           MOVE FUNCTION UPPER-CASE (SMALL) TO U
           MOVE FUNCTION LOWER-CASE (BIG) TO L
           IF FUNCTION UPPER-CASE (SMALL) IS ALPHABETIC-UPPER
               AND FUNCTION UPPER-CASE (SMALL) IS ALPHABETIC
               DISPLAY "UPPER IN LOCALE 1"
           ELSE DISPLAY "NOT UPPER IN LOCALE 1" END-IF
           IF FUNCTION LOWER-CASE (BIG) IS ALPHABETIC-LOWER
               AND FUNCTION LOWER-CASE (BIG) IS ALPHABETIC
               DISPLAY "LOWER IN LOCALE 1"
           ELSE DISPLAY "NOT LOWER IN LOCALE 1" END-IF
           GOBACK.
       END PROGRAM S14CC1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS LOC.
       SPECIAL-NAMES.
           LOCALE LOC IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SMALL PIC X(26) VALUE "abcdefghijklmnopqrstuvwxyz".
       01 BIG PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       LINKAGE SECTION.
       01 U PIC X(60).
       01 L PIC X(60).
       PROCEDURE DIVISION USING U L.
       SUB-P.
           MOVE FUNCTION UPPER-CASE (SMALL) TO U
           MOVE FUNCTION LOWER-CASE (BIG) TO L
           IF FUNCTION UPPER-CASE (SMALL) IS ALPHABETIC-UPPER
               AND FUNCTION UPPER-CASE (SMALL) IS ALPHABETIC
               DISPLAY "UPPER IN LOCALE 2"
           ELSE DISPLAY "NOT UPPER IN LOCALE 2" END-IF
           IF FUNCTION LOWER-CASE (BIG) IS ALPHABETIC-LOWER
               AND FUNCTION LOWER-CASE (BIG) IS ALPHABETIC
               DISPLAY "LOWER IN LOCALE 2"
           ELSE DISPLAY "NOT LOWER IN LOCALE 2" END-IF
           GOBACK.
       END PROGRAM S14CC2.
