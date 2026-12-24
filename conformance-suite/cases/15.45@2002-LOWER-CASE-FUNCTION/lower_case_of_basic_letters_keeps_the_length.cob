      *>--- conformance-case
      *> id: lower_case_of_basic_letters_keeps_the_length
      *> rules: [2002-RV-15.45.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:15.45.3 3): "The character string returned has the
      *> same length as argument-1 when there is a one-to-one
      *> correspondence". No locale is in effect for character
      *> classification (no such clause is written, §2002:12.2.5),
      *> and the basic letters correspond one to one
      *> (§2002:8.1.2.1), so every string of basic characters keeps
      *> its length: 26 letters, one letter, letters among other
      *> characters with spaces at the end, and an item of 40
      *> characters.
      *> What happens when the correspondence is not one to one is
      *> not shown: the length then depends on the locale
      *> specification, which is the implementor's.
      *> Fails if the result is trimmed or padded.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-LETTERS PIC X(26) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       01  W-LONG PIC X(40) VALUE "Abc".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION LENGTH
               (FUNCTION LOWER-CASE
               (W-LETTERS)) = 26
               DISPLAY "26 LETTERS"
           ELSE
               DISPLAY "WRONG: 26 LETTERS"
           END-IF
           IF FUNCTION LENGTH
               (FUNCTION LOWER-CASE
               ("A")) = 1
               DISPLAY "ONE LETTER"
           ELSE
               DISPLAY "WRONG: ONE LETTER"
           END-IF
           IF FUNCTION LENGTH
               (FUNCTION LOWER-CASE
               ("Ab 19-c  ")) = 9
               DISPLAY "MIXED"
           ELSE
               DISPLAY "WRONG: MIXED"
           END-IF
           IF FUNCTION LENGTH
               (FUNCTION LOWER-CASE
               (W-LONG)) = 40
               DISPLAY "40 CHARACTERS"
           ELSE
               DISPLAY "WRONG: 40 CHARACTERS"
           END-IF
           STOP RUN.
