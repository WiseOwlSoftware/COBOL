*>--- conformance-case
*> id: 2002-GR-C_2_1-T1_19-3
*> rules: [2002-GR-C.2.1-T1.19, 2014-GR-B.3.1-T1.41]
*> source-format: free
*> portable: unverified
*>---
*> §2002:C.2.1 Table 1 row 19: "Georgian: | 10A0-10C5, 10D0-10F6" A refusal: the data-name holds U+10FB, a character of
*> the Georgian script that is in no row of Annex C. §2002:8.1.2.1 GR4a: "A character in Annex C is included in the set
*> of extended letters if it exists in the implementor-defined compile-time coded character set", so this one is an
*> extended letter in no character set, and the word is illegal everywhere. A compiler that takes every letter of the
*> script accepts it.
*> The later text has the same rule: §2014:B.3.1 Table 1 row 41.
IDENTIFICATION DIVISION.
PROGRAM-ID. OUTGEO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  X჻Y PIC X VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
