      *>--- conformance-case
      *> id: pb7768_standard_compare_table_of_2002
      *> rules: [2002-AR-15.69.2-4, 2002-RV-15.69.3-5]
      *> accept: [2002]
      *> requires: [2002-B.3-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the function depends on an implementation of
      *> ISO/IEC 14651 (§2002:B.3 item 8).
      *> "If ordering-name-1 is not specified, the default ordering
      *> table 'ISO14651_2002_TABLE1' specified in ISO/IEC 14651:2001
      *> shall be used" (§2002:15.69.2 AR4).
      *> UTS #10 (Unicode Collation Algorithm), "Synchronization with
      *> ISO/IEC 14651", pairs that table with UCA 3.1.1, whose DUCET
      *> (allkeys.txt of that version) has the same weights, with the
      *> variable elements (marked * there) weighed at level 4 only.
      *> Derivation from that file, at level 4 where no level is given:
      *> SIGNS: ^ *020F is below - *0221: "<".
      *> O-STROKE: the letter U+00F8 has a primary of its own, 0B53,
      *> above o 0B4B: "<" at level 1, and "oz" is below it before the
      *> z counts: "<".
      *> YOGH: U+021D 0C37 is above z 0C13: "<".
      *> NUMERATOR: U+09F4 has the primary 0A0C, below b 0A29: "<".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7768A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SIGNS "
               FUNCTION STANDARD-COMPARE("a^b" "a-b").
           DISPLAY "O-STROKE 1 "
               FUNCTION STANDARD-COMPARE(N"o" NX"00F8" 1).
           DISPLAY "O-STROKE "
               FUNCTION STANDARD-COMPARE(N"oz" NX"00F80061").
           DISPLAY "YOGH "
               FUNCTION STANDARD-COMPARE(N"z" NX"021D").
           DISPLAY "NUMERATOR 3 "
               FUNCTION STANDARD-COMPARE(NX"006109F40062" N"ab" 3).
           STOP RUN.
