      *>--- conformance-case
      *> id: pb6450_constant_word_repetition
      *> rules: [SR-13.10.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6450 - a PICTURE repetition position names an integer constant-name whatever COBOL
      *> word spells it. §2023:13.10.3 SR2: "If constant-name-1 is an integer, it may also be used to
      *> specify repetition in a picture character-string". The constant-name is a user-defined word:
      *> §2023:8.3.2.1 admits basic letters, basic digits, hyphen and underscore ("The hyphen or underscore
      *> shall not appear as the first or last character"), and §2023:8.3.2.2 asks only that "each
      *> user-defined word shall contain at least one basic letter or extended letter", so a word may
      *> hold an underscore (MAX_LEN) and may begin with a digit (2ND-LEN).
      *> Expected values (13.10.4 GR1, the constant stands for its literal):
      *>   F1 is X(MAX_LEN) = X(5): VALUE "ABCDE" fits, length 5
      *>   F2 is X(2ND-LEN) = X(3): VALUE "ABC" fits, length 3
      *> Each leg fails if the repetition word is not substituted: the PICTURE is then malformed and the
      *> program is refused, or the item is one position long and the lengths differ.
      *> The refusal below the introducing edition: pb6450-constant-word-repetition-at-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6450REP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MAX_LEN CONSTANT AS 5.
       01 2ND-LEN CONSTANT AS 3.
       01 F1 PIC X(MAX_LEN) VALUE "ABCDE".
       01 F2 PIC X(2ND-LEN) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION LENGTH (F1) = 5 AND F1 = "ABCDE"
               DISPLAY "F1 X(MAX_LEN) IS X(5)"
           ELSE
               DISPLAY "F1 WRONG"
           END-IF
           IF FUNCTION LENGTH (F2) = 3 AND F2 = "ABC"
               DISPLAY "F2 X(2ND-LEN) IS X(3)"
           ELSE
               DISPLAY "F2 WRONG"
           END-IF
           STOP RUN.
