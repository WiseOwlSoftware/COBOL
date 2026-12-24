      *>--- conformance-case
      *> id: pb7768_standard_compare_table_of_2014
      *> rules: [2014-AR-15.79.2-5, 2014-RV-15.79.3-5]
      *> accept: [2014]
      *> requires: [2014-A.3-19, 2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the function depends on an implementation of
      *> ISO/IEC 14651 (§2014:A.3 item 19).
      *> "If ordering-name-1 is not specified, the default ordering
      *> table 'ISO14651_2010_TABLE1' described in Appendix A of ISO/IEC
      *> 14651:2011 shall be used" (§2014:15.79.2 AR5).
      *> UTS #10 (Unicode Collation Algorithm), "Synchronization with
      *> ISO/IEC 14651", pairs that table with UCA 6.0.0, whose DUCET
      *> (allkeys.txt of that version) has the same weights, with the
      *> variable elements (marked * there) weighed at level 4 only.
      *> Derivation from that file, at level 4 where no level is given:
      *> SIGNS: ^ *020F is below - *0230: "<".
      *> O-STROKE: U+00F8 is the primary of o, 1724, and an element of
      *> level 2: "=" at level 1, and "oz" is above it, z against a:
      *> ">".
      *> YOGH: U+021D 1873 is above z 1844: "<".
      *> NUMERATOR: U+09F4 is variable, *1492: "=" through level 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7768B.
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
