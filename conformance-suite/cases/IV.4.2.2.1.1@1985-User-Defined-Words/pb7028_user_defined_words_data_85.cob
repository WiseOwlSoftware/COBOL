      *>--- conformance-case
      *> id: pb7028_user_defined_words_data_85
      *> rules: [1985-SR-IV.4.2.2.1.1-L2.1, 1985-SR-IV.4.2.2.1.1-L2.3,
      *>    1985-SR-IV.4.2.2.1.1-L2.4, 1985-SR-IV.4.2.2.1.1-L2.6,
      *>    1985-SR-IV.4.2.2.1.1-L2.14]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: five of the disjoint sets of user-defined
      *> words (§1985:IV.4.2.2.1.1, cite.py: OK: "Within a given
      *> source program, but excluding any contained program, the
      *> user-defined words are grouped into the following disjoint
      *> sets:"): alphabet-names, class-names, condition-names with
      *> data-names and record-names, index-names, and
      *> symbolic-characters. Each word is "selected from the set of
      *> characters 'A', 'B', 'C', ... , 'Z', '0', ... , '9', and '-',
      *> except that the '-' may not appear as the first or last
      *> character" (§1985:IV.4.2.2.1.1 p1, cite.py: OK), "must
      *> contain at least one alphabetic character"
      *> (§1985:IV.4.2.2.1.1 p5, cite.py: OK) and has at most 30
      *> characters (§1985:IV.4.2.2.1 p1, cite.py: OK).
      *> The program defines the alphabet-name AL-1 (the characters A,
      *> B, C in that ordinal order), the class-name DIGIT-CL, the
      *> symbolic-character SC-B as the character at ordinal position
      *> 2 in AL-1, the record-name REC-A with the data-name FLD-1 and
      *> its condition-name COND-SEVEN, the index-name IDX-1, and two
      *> data-names that stress the formation rule: 2ND-ITEM (begins
      *> with a digit, has a letter) and a name of exactly 30
      *> characters.
      *> Derivation: FLD-1 starts as 7, a digit of DIGIT-CL, and
      *> COND-SEVEN is true: A and B show. MOVE SC-B moves the
      *> character of ordinal position 2 of AL-1, B (C shows B). The
      *> index IDX-1 is set to 2 and the second table entry receives Z
      *> (D shows Z). MOVE Q to FLD-1 makes the group REC-A show Q
      *> (E). F shows the values of the two stress names, 2 and ok.
      *> How it can fail: a compiler that refuses a digit-led or
      *> 30-character word, mixes the sets (a condition-name taken for
      *> a data-name) or places the symbolic-character at the wrong
      *> ordinal position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028UDD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL-1 IS "A" "B" "C"
           SYMBOLIC CHARACTERS SC-B IS 2 IN AL-1
           CLASS DIGIT-CL IS "0123456789".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-A.
           05  FLD-1 PIC X VALUE "7".
               88  COND-SEVEN VALUE "7".
       01  TBL.
           05  ENT-1 PIC X OCCURS 2 TIMES INDEXED BY IDX-1.
       01  2ND-ITEM PIC X VALUE "2".
       01  ABCDEFGHIJKLMNOPQRSTUVWXYZ-123 PIC XX VALUE "ok".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FLD-1 IS DIGIT-CL DISPLAY "A CLASS".
           IF COND-SEVEN DISPLAY "B COND".
           MOVE SC-B TO FLD-1.
           DISPLAY "C " FLD-1.
           SET IDX-1 TO 2.
           MOVE "Z" TO ENT-1 (IDX-1).
           DISPLAY "D " ENT-1 (2).
           MOVE "Q" TO FLD-1.
           DISPLAY "E " REC-A.
           DISPLAY "F " 2ND-ITEM " " ABCDEFGHIJKLMNOPQRSTUVWXYZ-123.
           STOP RUN.
