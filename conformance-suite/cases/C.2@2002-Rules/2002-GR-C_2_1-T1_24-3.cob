*>--- conformance-case
*> id: 2002-GR-C_2_1-T1_24-3
*> rules: [2002-GR-C.2.1-T1.24, 2014-GR-B.3.1-T1.56]
*> source-format: free
*> portable: unverified
*>---
*> §2002:C.2.1 Table 1 row 24: "Hangul: | AC00-D7A3" A refusal: the data-name holds U+3131, a character of the Hangul
*> script that is in no row of Annex C. §2002:8.1.2.1 GR4a: "A character in Annex C is included in the set of extended
*> letters if it exists in the implementor-defined compile-time coded character set", so this one is an extended letter
*> in no character set, and the word is illegal everywhere. A compiler that takes every letter of the script accepts it.
*> The later text has the same rule: §2014:B.3.1 Table 1 row 56.
IDENTIFICATION DIVISION.
PROGRAM-ID. OUTHAN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  XㄱY PIC X VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
