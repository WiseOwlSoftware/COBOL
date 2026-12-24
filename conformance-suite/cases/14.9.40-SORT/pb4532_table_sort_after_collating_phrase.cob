*>--- conformance-case
*> id: pb4532_table_sort_after_collating_phrase
*> rules: [GR-14.9.40.4-5, GR-12.3.6.4-10, 2014-GR-14.9.36.3-5, 2014-GR-12.3.5.3-10]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4532, PB4613. Fails on the fault that record is of: Table SORT without COLLATING SEQUENCE reuses the alphabet of
*> an earlier SORT's COLLATING SEQUENCE phrase.
*> §2023:14.9.40.4 5): the collating sequence for alphanumeric keys is "determined at the beginning of the execution of the
*> SORT statement", a) by the COLLATING SEQUENCE phrase "if specified, in this SORT statement", otherwise b) "Second, the
*> collating sequences established as the program collating sequences." The third SORT has no phrase and the program names no
*> PROGRAM COLLATING SEQUENCE, so by §2023:12.3.6.4 10) "the initial program collating sequences are the native alphanumeric
*> collating sequence and the native national collating sequence": the native (ASCII) sequence applies and "AaBb" sorts to
*> "ABab", as the first SORT did. (The second line's order of A/a and B/b is undefined by §2023:14.9.40.4 4) without
*> DUPLICATES; it is not the subject.) The rules are in the 2014 edition.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4532FN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET CI IS "A" ALSO "a" "B" ALSO "b".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T VALUE "bAaB".
   05 E PIC X OCCURS 4 TIMES.
PROCEDURE DIVISION.
    SORT E ON ASCENDING KEY E
    DISPLAY "NATIVE 1 " T
    SORT E ON ASCENDING KEY E COLLATING SEQUENCE IS CI
    DISPLAY "CI       " T
    SORT E ON ASCENDING KEY E
    DISPLAY "NATIVE 2 " T
    STOP RUN.
