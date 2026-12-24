*>--- conformance-case
*> id: 2002-GR-C_2_1-T1_11-3
*> rules: [2002-GR-C.2.1-T1.11, 2014-GR-B.3.1-T1.21]
*> source-format: free
*> portable: unverified
*>---
*> §2002:C.2.1 Table 1 row 11: "Oriya: | 0B01-0B03, 0B05-0B0C, 0B0F-0B10, 0B13-0B28, 0B2A-0B30, 0B32-0B33, 0B36-0B39,
*> 0B3E-0B43, 0B47-0B48, 0B4B-0B4D, 0B5C-0B5D, 0B5F-0B61" A refusal: the data-name holds U+0B70, a character of the
*> Oriya script that is in no row of Annex C. §2002:8.1.2.1 GR4a: "A character in Annex C is included in the set of
*> extended letters if it exists in the implementor-defined compile-time coded character set", so this one is an
*> extended letter in no character set, and the word is illegal everywhere. A compiler that takes every letter of the
*> script accepts it.
*> The later text has the same rule: §2014:B.3.1 Table 1 row 21.
IDENTIFICATION DIVISION.
PROGRAM-ID. OUTORI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  X୰Y PIC X VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
