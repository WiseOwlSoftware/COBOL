*>--- conformance-case
*> id: letter_without_a_mapping_in_annex_d
*> rules: [2002-GR-8.1.2.1-4, 2014-GR-8.1.2.1-4]
*> accept: [2002, 2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2002:8.1.2.1 GR4, §2014:8.1.2.1 GR4: 2170, SMALL ROMAN NUMERAL ONE, is a special character of Annex C of the first
*> and of Annex B of the second, and may stand inside a word. The data description entry and the MOVE statement write the
*> same name.
*> The control of letter-without-a-mapping-in-annex-d-is-not-folded, whose entry has 2160, ROMAN NUMERAL ONE.
*> The program applies to an implementation that has this character in its compile-time coded character set.
IDENTIFICATION DIVISION.
PROGRAM-ID. ANNDROC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XⅰY PIC X(8) VALUE "ACCEPTED".
01 W PIC X(8).
PROCEDURE DIVISION.
MAIN-P.
    MOVE XⅰY TO W
    DISPLAY W
    STOP RUN.
