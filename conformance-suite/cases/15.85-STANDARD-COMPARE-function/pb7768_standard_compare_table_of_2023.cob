      *>--- conformance-case
      *> id: pb7768_standard_compare_table_of_2023
      *> rules: [AR-15.85.3-5, RV-15.85.4-5]
      *> accept: {from: 2023}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the function depends on an implementation of
      *> ISO/IEC 14651 (§2023:A.3 item 25).
      *> "If ordering-name-1 is not specified, the default ordering
      *> table 'ISO 14651_2020_TABLE1' described in Annex A of ISO/IEC
      *> 14651:2020 shall be used" (§2023:15.85.3 AR5).
      *> UTS #10 (Unicode Collation Algorithm), "Synchronization with
      *> ISO/IEC 14651", pairs that table with UCA 13.0.0, whose DUCET
      *> (allkeys.txt of that version) has the same weights, with the
      *> variable elements (marked * there) weighed at level 4 only.
      *> Derivation from that file, at level 4 where no level is given:
      *> SIGNS: ^ *04B7 is above - *020D: ">".
      *> O-STROKE: U+00F8 is the primary of o, 213C, and an element of
      *> level 2: "=" at level 1, and "oz" is above it, z against a:
      *> ">".
      *> YOGH: U+021D 2282 is below z 2286: ">".
      *> NUMERATOR: U+09F4 is variable, *1D56: "=" through level 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7768C.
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
