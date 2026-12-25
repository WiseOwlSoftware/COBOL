*>--- conformance-case
*> id: 2002-SR-13_16_38_5-T12_2
*> rules: [2002-SR-13.16.38.5-T12.2, 2014-SR-13.18.40.5-T12.2, SR-13.18.40.6-T11.2, 2014-SR-13.18.40.2-2, 2002-SR-13.16.38.2-2]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2002:13.16.38.5 Table 12 row 2: "cs | | | | X |" §2002:13.16.38.5 p9: "An 'x' at an intersection indicates that the
*> symbol at the top of the column may precede (but not necessarily immediately) in character-string-1 the symbol at the
*> left of the row." The one x of the row of the currency symbol is in the column of +. The legal side: of three
*> pictures with the LOCALE phrase, one has the currency symbol after +, one has it first, and one has none. A compiler
*> that refuses one of them fails. The tests 2002-SR-13_16_38_5-T12_2-2 and 2002-SR-13_16_38_5-T12_2-3 hold the
*> refusals.
*> The later texts have the same rule: §2014:13.18.40.5 Table 12 row 2, §2023:13.18.40.6 Table 11 row 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. PICLEG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  ED1 PIC +$ZZ9.99 LOCALE SIZE 12.
01  ED2 PIC $ZZ9 LOCALE SIZE 12.
01  ED3 PIC +ZZ9 LOCALE SIZE 12.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
