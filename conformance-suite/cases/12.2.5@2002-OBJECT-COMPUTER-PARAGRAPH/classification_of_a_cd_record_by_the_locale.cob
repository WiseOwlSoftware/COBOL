      *>--- conformance-case
      *> id: classification_of_a_cd_record_by_the_locale
      *> rules: [2002-GR-12.2.5.3-7, 2002-GR-12.2.5.3-8]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.3 GR7 - "When the CHARACTER CLASSIFICATION
      *> clause is specified, the cultural convention specification
      *> LC_CTYPE from the specified locales are used for: a) the
      *> uppercase and lowercase mappings of characters for the
      *> UPPER-CASE and LOWER-CASE intrinsic functions."
      *> The operands are a record of the communication section, the
      *> one under the CD entry, and an item of working-storage. The
      *> first program has the classification of L1, the second that of
      *> L2, and the harness promises that the two locales map the
      *> basic letters differently, in both functions. So the results
      *> for the record differ between the programs, and within a
      *> program the record and the item give the same. The letters are
      *> the locales' and are not shown; g2obj02_classification_cd_
      *> record shows those of one locale and is not portable.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDCLSA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS L1.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-LETTERS PIC X(26).
       01  U1        PIC X(80).
       01  L-1       PIC X(80).
       01  U2        PIC X(80).
       01  L-2       PIC X(80).
       01  W-RESULT  PIC X(80).
       COMMUNICATION SECTION.
       CD  IN-CD FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           MESSAGE COUNT IS IN-CNT.
       01  IN-REC.
           05 IN-LETTERS   PIC X(26).
           05 FILLER       PIC X(61).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "abcdefghijklmnopqrstuvwxyz" TO IN-LETTERS W-LETTERS
           MOVE FUNCTION UPPER-CASE (IN-LETTERS) TO U1
           MOVE FUNCTION UPPER-CASE (W-LETTERS) TO W-RESULT
           IF U1 = W-RESULT DISPLAY "UPPER ONE MAPPING"
           ELSE DISPLAY "UPPER TWO MAPPINGS" END-IF
           MOVE "ABCDEFGHIJKLMNOPQRSTUVWXYZ" TO IN-LETTERS W-LETTERS
           MOVE FUNCTION LOWER-CASE (IN-LETTERS) TO L-1
           MOVE FUNCTION LOWER-CASE (W-LETTERS) TO W-RESULT
           IF L-1 = W-RESULT DISPLAY "LOWER ONE MAPPING"
           ELSE DISPLAY "LOWER TWO MAPPINGS" END-IF
           CALL "CDCLSB" USING U2 L-2
           IF U1 NOT = U2 DISPLAY "UPPER BY THE LOCALE"
           ELSE DISPLAY "UPPER NOT BY THE LOCALE" END-IF
           IF L-1 NOT = L-2 DISPLAY "LOWER BY THE LOCALE"
           ELSE DISPLAY "LOWER NOT BY THE LOCALE" END-IF
           STOP RUN.
       END PROGRAM CDCLSA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDCLSB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS L2.
       SPECIAL-NAMES.
           LOCALE L2 IS SUITE-OTHER-LC-CTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  U2        PIC X(80).
       01  L-2       PIC X(80).
       COMMUNICATION SECTION.
       CD  IN-CD FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           MESSAGE COUNT IS IN-CNT.
       01  IN-REC.
           05 IN-LETTERS   PIC X(26).
           05 FILLER       PIC X(61).
       PROCEDURE DIVISION USING U2 L-2.
       MAIN-PARA.
           MOVE "abcdefghijklmnopqrstuvwxyz" TO IN-LETTERS
           MOVE FUNCTION UPPER-CASE (IN-LETTERS) TO U2
           MOVE "ABCDEFGHIJKLMNOPQRSTUVWXYZ" TO IN-LETTERS
           MOVE FUNCTION LOWER-CASE (IN-LETTERS) TO L-2
           GOBACK.
       END PROGRAM CDCLSB.
