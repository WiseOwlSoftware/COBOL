      *>--- conformance-case
      *> id: each_half_of_a_surrogate_pair_is_one_position
      *> rules: [2002-GR-8.5.1.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.3 GR2: the high half and the low half of a
      *> four-octet UTF-16 sequence "are each treated as a single
      *> character position". Where the code elements of the
      *> alphabet UTF-16 are counted from one and the national
      *> set is UTF-16, the ordinal numbers 55358 and 56833 are
      *> X"D83D" and X"DE00", the two halves of one pair; with
      *> any other correspondence they are two characters all the
      *> same, so the output does not depend on it. Every
      *> operation takes them as two characters: STRING moves its
      *> pointer by two, INSPECT counts two, reference
      *> modification selects each, REVERSE exchanges them, and a
      *> MOVE to an item of one position keeps the first alone.
      *> An implementation that takes a pair as one character
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAIRREL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET W16 FOR NATIONAL IS UTF-16
           SYMBOLIC CHARACTERS FOR NATIONAL HI IS 55358 IN W16
           SYMBOLIC CHARACTERS FOR NATIONAL LO IS 56833 IN W16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC N(2).
       01  Y PIC N(2).
       01  Z PIC N(1).
       01  P PIC 9 VALUE 1.
       01  T PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING HI LO DELIMITED BY SIZE INTO X WITH POINTER P
           IF P = 3 DISPLAY "STRING 2" ELSE DISPLAY "STRING NOT 2".
           INSPECT X TALLYING T FOR CHARACTERS
           IF T = 2 DISPLAY "TALLY 2" ELSE DISPLAY "TALLY NOT 2".
           IF X (1:1) = HI AND X (2:1) = LO DISPLAY "REFMOD OK"
           ELSE DISPLAY "REFMOD BAD".
           MOVE FUNCTION REVERSE (X) TO Y
           IF Y (1:1) = LO AND Y (2:1) = HI DISPLAY "REVERSE OK"
           ELSE DISPLAY "REVERSE BAD".
           MOVE X TO Z
           IF Z = HI DISPLAY "TRUNC OK" ELSE DISPLAY "TRUNC BAD".
           STOP RUN.
