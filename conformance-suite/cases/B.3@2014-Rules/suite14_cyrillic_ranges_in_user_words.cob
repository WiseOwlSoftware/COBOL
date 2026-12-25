*>--- conformance-case
*> id: suite14_cyrillic_ranges_in_user_words
*> rules: [2014-GR-B.3.1-T1.3]
*> accept: [2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2014:B.3.1, the Cyrillic row: 0400-0481, 048C-04C4, 04C7-04C8, 04CB-04CC, 04D0-04F5, 04F8-04F9. More letters of the first range are
*> in suite14_cyrillic_letters_in_user_words. Here each data-name holds the two ends of one range: 0400 and 0481 with 0450 and
*> 0480, their small and capital letters, 048C and 04C4 with
*> 048D and 04C3, 04C7 with 04C8, 04CB with 04CC, 04D0 and 04F5 with 04D1 and 04F4, 04F8 with 04F9. The names are referenced with
*> the capital and the small letters exchanged (§2014:8.1.2.1 GR4c). The program applies to an implementation that has extended
*> letters and these characters in its compile-time coded character set (§2014:8.1.2.1 GR4a).
*> Fails if a letter of one of the ranges is refused in a word.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24CYRNG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R0-Ѐҁ PIC X(9) VALUE "0400-0481".
01 R1-Ҍӄ PIC X(9) VALUE "048C-04C4".
01 R2-Ӈӈ PIC X(9) VALUE "04C7-04C8".
01 R3-Ӌӌ PIC X(9) VALUE "04CB-04CC".
01 R4-Ӑӵ PIC X(9) VALUE "04D0-04F5".
01 R5-Ӹӹ PIC X(9) VALUE "04F8-04F9".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY R0-ѐҀ
    DISPLAY R1-ҍӃ
    DISPLAY R2-ӈӇ
    DISPLAY R3-ӌӋ
    DISPLAY R4-ӑӴ
    DISPLAY R5-ӹӸ
    STOP RUN.
