*>--- conformance-case
*> id: 2002-GR-C_2_1-T1_25
*> rules: [2002-GR-C.2.1-T1.25, 2014-GR-B.3.1-T1.57]
*> accept: [2002, 2014]
*> requires: [A.4.6]
*> source-format: free
*>---
*> §2002:C.2.1, the row "Digits:": 0030-0039 and 14 more ranges, of the
*> Arabic to the Tibetan digits. The row "Digits:" of §2014:B.3.1 has them
*> too. The data-names hold the first and the last digit of each of the 14
*> ranges, and each item holds the code of its digit. The words differ in
*> the digit alone, so the digits of two scripts with one value (0660 and
*> 06F0 are both zero) are two characters.
*> An extended digit is permitted where the compile-time character set has
*> it (§2002:8.1.2.1 GR4a), element A.4.6.
*> Fails if one of the digits is refused in a word, or is taken for the
*> basic digit of its value: the names are then not unique.
IDENTIFICATION DIVISION.
PROGRAM-ID. DIGITS2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ITEM-٠ PIC X(4) VALUE "0660".
01 ITEM-٩ PIC X(4) VALUE "0669".
01 ITEM-۰ PIC X(4) VALUE "06F0".
01 ITEM-۹ PIC X(4) VALUE "06F9".
01 ITEM-० PIC X(4) VALUE "0966".
01 ITEM-९ PIC X(4) VALUE "096F".
01 ITEM-০ PIC X(4) VALUE "09E6".
01 ITEM-৯ PIC X(4) VALUE "09EF".
01 ITEM-੦ PIC X(4) VALUE "0A66".
01 ITEM-੯ PIC X(4) VALUE "0A6F".
01 ITEM-૦ PIC X(4) VALUE "0AE6".
01 ITEM-૯ PIC X(4) VALUE "0AEF".
01 ITEM-୦ PIC X(4) VALUE "0B66".
01 ITEM-୯ PIC X(4) VALUE "0B6F".
01 ITEM-௧ PIC X(4) VALUE "0BE7".
01 ITEM-௯ PIC X(4) VALUE "0BEF".
01 ITEM-౦ PIC X(4) VALUE "0C66".
01 ITEM-౯ PIC X(4) VALUE "0C6F".
01 ITEM-೦ PIC X(4) VALUE "0CE6".
01 ITEM-೯ PIC X(4) VALUE "0CEF".
01 ITEM-൦ PIC X(4) VALUE "0D66".
01 ITEM-൯ PIC X(4) VALUE "0D6F".
01 ITEM-๐ PIC X(4) VALUE "0E50".
01 ITEM-๙ PIC X(4) VALUE "0E59".
01 ITEM-໐ PIC X(4) VALUE "0ED0".
01 ITEM-໙ PIC X(4) VALUE "0ED9".
01 ITEM-༠ PIC X(4) VALUE "0F20".
01 ITEM-༩ PIC X(4) VALUE "0F29".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY ITEM-٠
    DISPLAY ITEM-٩
    DISPLAY ITEM-۰
    DISPLAY ITEM-۹
    DISPLAY ITEM-०
    DISPLAY ITEM-९
    DISPLAY ITEM-০
    DISPLAY ITEM-৯
    DISPLAY ITEM-੦
    DISPLAY ITEM-੯
    DISPLAY ITEM-૦
    DISPLAY ITEM-૯
    DISPLAY ITEM-୦
    DISPLAY ITEM-୯
    DISPLAY ITEM-௧
    DISPLAY ITEM-௯
    DISPLAY ITEM-౦
    DISPLAY ITEM-౯
    DISPLAY ITEM-೦
    DISPLAY ITEM-೯
    DISPLAY ITEM-൦
    DISPLAY ITEM-൯
    DISPLAY ITEM-๐
    DISPLAY ITEM-๙
    DISPLAY ITEM-໐
    DISPLAY ITEM-໙
    DISPLAY ITEM-༠
    DISPLAY ITEM-༩
    STOP RUN.
