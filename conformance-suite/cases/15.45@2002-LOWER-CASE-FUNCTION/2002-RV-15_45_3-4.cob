      *>--- conformance-case
      *> id: 2002-RV-15_45_3-4
      *> rules: [2002-RV-15.45.3-4, 2014-RV-15.53.3-6,
      *>    RV-15.57.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:15.45.3 4): "If there is no corresponding lowercase
      *> letter for a given uppercase letter, that letter is
      *> unchanged in the returned value". DOUBLE-STRUCK CAPITAL C,
      *> position 8451 of UCS-4, is an uppercase letter with no
      *> lowercase letter in ISO/IEC 10646-1. The function returns it
      *> as it is, alone and between letters that do have a
      *> corresponding letter, which change (rule 1).
      *> The second program has a locale in effect for character
      *> classification, the system default: "when a locale is in
      *> effect for character classification and there is no
      *> lowercase correspondence specified in the locale, the letter
      *> or letters are unchanged in the returned value." What a
      *> locale specifies is its own: if the value is another letter,
      *> the class conditions, which ask the same locale, shall say
      *> that the locale has the two as a letter of each case.
      *> The position: the UCS-4 sequence is "the order in which
      *> characters appear in ISO/IEC 10646-1" (§2002:12.2.6.3 GR7f),
      *> and U+2102 is taken to be at its code, 8450, and one. No
      *> capital letter without a small one comes before the first
      *> code position with no character, so the test cannot do
      *> without that reading. §2014:15.53.3 RV6 and §2023:15.57.4
      *> RV6 have the same words.
      *> §2014:12.3.6.3 GR7 gives the UCS-4 sequence.
      *> Fails if the letter is replaced by another.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LWNONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ UCS-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET UCS-SEQ FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC N(1).
       01 S PIC N(3).
       01 R PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CHAR-NATIONAL (8451) TO C
           IF FUNCTION LOWER-CASE (C) = C
               DISPLAY "ALONE OK"
           ELSE
               DISPLAY "ALONE WRONG"
           END-IF
           STRING N"A" C N"B" DELIMITED BY SIZE INTO S
           MOVE FUNCTION LOWER-CASE (S) TO R
           IF R (1:1) = N"a" AND R (3:1) = N"b"
               DISPLAY "NEIGHBOURS OK"
           ELSE
               DISPLAY "NEIGHBOURS WRONG"
           END-IF
           IF R (2:1) = C
               DISPLAY "BETWEEN OK"
           ELSE
               DISPLAY "BETWEEN WRONG"
           END-IF
           CALL "LWNONEL"
           STOP RUN.
       END PROGRAM LWNONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LWNONEL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT SYSTEM-DEFAULT
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ UCS-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET UCS-SEQ FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC N(1).
       01 D PIC N(1).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CHAR-NATIONAL (8451) TO C
           MOVE FUNCTION LOWER-CASE (C) TO D
           IF D = C OR (C IS ALPHABETIC-UPPER
               AND D IS ALPHABETIC-LOWER)
               DISPLAY "LOCALE OK"
           ELSE
               DISPLAY "LOCALE WRONG"
           END-IF
           EXIT PROGRAM.
       END PROGRAM LWNONEL.
