      *>--- conformance-case
      *> id: standard_compare_by_each_named_table
      *> rules: [2002-AR-15.69.2-4, 2014-AR-15.79.2-5]
      *> accept: [2002, 2014]
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:15.69.2 AR4, §2014:15.79.2 AR5: "Ordering-name-1
      *> identifies the ordering table to be used for the comparison."
      *> SUITE-ORDER-TABLE is a table in which o and U+00F8 are equal
      *> at level 1, SUITE-OTHER-ORDER-TABLE one that puts o first
      *> there; a program names one table, so each has its own program.
      *> Without an ordering-name the default table is used:
      *> 'ISO14651_2002_TABLE1' at 2002, where U+00F8 is a letter after
      *> o, and 'ISO14651_2010_TABLE1' at 2014, where it is an o with a
      *> mark, which level 1 does not see
      *> (pb7768_standard_compare_table_of_2002 and _of_2014). So at
      *> each edition one named table gives another result than the
      *> default. Fails if a table is looked up by the ordering-name
      *> and the comparison is still by the default one.
      *> The last line of M12STDD has no ordering-name either: "If
      *> ordering-name-1 is not specified, the default ordering table"
      *> is used, not the one of the ORDER TABLE clause. Fails at 2014
      *> if that one is used (< and not =).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12STDC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT IS SUITE-ORDER-TABLE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FIRST TABLE   "
               FUNCTION STANDARD-COMPARE(N"o" NX"00F8" OT 1).
           CALL "M12STDD".
           DISPLAY "DEFAULT TABLE "
               FUNCTION STANDARD-COMPARE(N"o" NX"00F8" 1).
           STOP RUN.
       END PROGRAM M12STDC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12STDD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OU IS SUITE-OTHER-ORDER-TABLE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SECOND TABLE  "
               FUNCTION STANDARD-COMPARE(N"o" NX"00F8" OU 1).
           DISPLAY "DEFAULT BESIDE THE SECOND "
               FUNCTION STANDARD-COMPARE(N"o" NX"00F8" 1).
           EXIT PROGRAM.
       END PROGRAM M12STDD.
