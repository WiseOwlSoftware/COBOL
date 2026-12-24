*>--- conformance-case
*> id: 2002-GR-C_2_1-T1_5-3
*> rules: [2002-GR-C.2.1-T1.5, 2014-GR-B.3.1-T1.5, 2014-GR-B.3.1-T1.6]
*> source-format: free
*> portable: unverified
*>---
*> §2002:C.2.1 Table 1 row 5: "Hebrew: | 05B0-05B9, 05BB-05BD, 05BF, 05C1-05C2, 05D0-05EA, 05F0-05F2" A refusal: the
*> data-name holds U+05F3, a character of the Hebrew script that is in no row of Annex C. §2002:8.1.2.1 GR4a: "A
*> character in Annex C is included in the set of extended letters if it exists in the implementor-defined compile-time
*> coded character set", so this one is an extended letter in no character set, and the word is illegal everywhere. A
*> compiler that takes every letter of the script accepts it.
*> The later texts have the same rule: §2014:B.3.1 Table 1 row 5, §2014:B.3.1 Table 1 row 6.
IDENTIFICATION DIVISION.
PROGRAM-ID. OUTHEB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  X׳Y PIC X VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
