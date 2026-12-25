      *>--- conformance-case
      *> id: 2002-RV-15_78_3-4
      *> rules: [2002-RV-15.78.3-4, 2014-RV-15.90.3-6,
      *>    RV-15.97.4-6, 2002-RV-15.5-T22.73]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:15.78.3 4): "If there is no corresponding uppercase
      *> letter for a given lowercase letter, that letter is
      *> unchanged in the returned value". LATIN SMALL LETTER KRA,
      *> position 313 of UCS-4, is a lowercase letter with no
      *> uppercase letter in ISO/IEC 10646-1. The function returns it
      *> as it is, alone and between letters that do have a
      *> corresponding letter, which change (rule 1).
      *> The second program has a locale in effect for character
      *> classification, the system default: "when a locale is in
      *> effect for character classification and there is no
      *> uppercase correspondence specified in the locale for a given
      *> letter or letters, the letter or letters are unchanged in
      *> the returned value." What a locale specifies is its own: if the
      *> value is another letter, the class conditions, which ask the
      *> same locale, shall say that the locale has the two as a letter
      *> of each case.
      *> The position: the UCS-4 sequence is "the order in which
      *> characters appear in ISO/IEC 10646-1" (§2002:12.2.6.3 GR7f).
      *> Every code position up to U+0138 is taken, so its position
      *> is its code, 312, and one. §2014:15.90.3 RV6 and
      *> §2023:15.97.4 RV6 have the same words.
      *> §2014:12.3.6.3 GR7 gives the UCS-4 sequence.
      *> Fails if the letter is replaced by another.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPNONE.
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
           MOVE FUNCTION CHAR-NATIONAL (313) TO C
           IF FUNCTION UPPER-CASE (C) = C
               DISPLAY "ALONE OK"
           ELSE
               DISPLAY "ALONE WRONG"
           END-IF
           STRING N"a" C N"b" DELIMITED BY SIZE INTO S
           MOVE FUNCTION UPPER-CASE (S) TO R
           IF R (1:1) = N"A" AND R (3:1) = N"B"
               DISPLAY "NEIGHBOURS OK"
           ELSE
               DISPLAY "NEIGHBOURS WRONG"
           END-IF
           IF R (2:1) = C
               DISPLAY "BETWEEN OK"
           ELSE
               DISPLAY "BETWEEN WRONG"
           END-IF
           CALL "UPNONEL"
           STOP RUN.
       END PROGRAM UPNONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPNONEL.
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
           MOVE FUNCTION CHAR-NATIONAL (313) TO C
           MOVE FUNCTION UPPER-CASE (C) TO D
           IF D = C OR (C IS ALPHABETIC-LOWER
               AND D IS ALPHABETIC-UPPER)
               DISPLAY "LOCALE OK"
           ELSE
               DISPLAY "LOCALE WRONG"
           END-IF
           EXIT PROGRAM.
       END PROGRAM UPNONEL.
