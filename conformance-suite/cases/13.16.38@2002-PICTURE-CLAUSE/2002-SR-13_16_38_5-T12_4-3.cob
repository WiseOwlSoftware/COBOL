*>--- conformance-case
*> id: 2002-SR-13_16_38_5-T12_4-3
*> rules: [2002-SR-13.16.38.5-T12.4, 2014-SR-13.18.40.5-T12.4, SR-13.18.40.6-T11.4]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.38.5 Table 12 row 4: "+ | | | | |" §2002:13.16.38.5 p9: "An 'x' at an intersection indicates that the
*> symbol at the top of the column may precede (but not necessarily immediately) in character-string-1 the symbol at the
*> left of the row." The row of + has no x, so no symbol may precede it. A refusal: the picture $+9 with the LOCALE
*> phrase has the currency symbol before +. A compiler that accepts it fails. No locale-name is used, so the program
*> cannot be refused for a locale that an implementation does not have.
*> The later texts have the same rule: §2014:13.18.40.5 Table 12 row 4, §2023:13.18.40.6 Table 11 row 4.
IDENTIFICATION DIVISION.
PROGRAM-ID. PICLOCP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  ED1 PIC $+9 LOCALE SIZE 6.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
