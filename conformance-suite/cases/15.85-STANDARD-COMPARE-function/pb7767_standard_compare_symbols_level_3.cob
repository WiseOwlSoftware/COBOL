      *>--- conformance-case
      *> id: pb7767_standard_compare_symbols_level_3
      *> rules: [RV-15.85.4-5, 2014-RV-15.79.3-5, 2002-RV-15.69.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the function depends on an implementation of
      *> ISO/IEC 14651 (§2023:A.3 item 25).
      *> "Argument-1 and argument-2 are compared in accordance with the
      *> ordering table and ordering level being used, as specified in
      *> ISO/IEC 14651:2001" (§2002:15.69.3 RV5; the later editions name
      *> theirs). The default table of each edition,
      *> ISO14651_2002_TABLE1, ISO14651_2010_TABLE1 and
      *> ISO14651_2020_TABLE1, gives each of + < = ^ ~ | - % the entry
      *> IGNORE;IGNORE;IGNORE and a weight at level 4 only, and $ a
      *> weight at level 1, below that of every letter.
      *> Derivation: at level 3 a text with one of the eight signs
      *> between a and b equals "ab"; "a$b" is less than "ab", because
      *> $ precedes b at level 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7767A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "+ "
               FUNCTION STANDARD-COMPARE("a+b" "ab" 3).
           DISPLAY "< "
               FUNCTION STANDARD-COMPARE("a<b" "ab" 3).
           DISPLAY "= "
               FUNCTION STANDARD-COMPARE("a=b" "ab" 3).
           DISPLAY "^ "
               FUNCTION STANDARD-COMPARE("a^b" "ab" 3).
           DISPLAY "~ "
               FUNCTION STANDARD-COMPARE("a~b" "ab" 3).
           DISPLAY "| "
               FUNCTION STANDARD-COMPARE("a|b" "ab" 3).
           DISPLAY "- "
               FUNCTION STANDARD-COMPARE("a-b" "ab" 3).
           DISPLAY "% "
               FUNCTION STANDARD-COMPARE("a%b" "ab" 3).
           DISPLAY "$ "
               FUNCTION STANDARD-COMPARE("a$b" "ab" 3).
           STOP RUN.
