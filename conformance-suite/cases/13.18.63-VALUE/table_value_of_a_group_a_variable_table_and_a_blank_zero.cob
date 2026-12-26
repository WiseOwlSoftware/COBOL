*>--- conformance-case
*> id: table_value_of_a_group_a_variable_table_and_a_blank_zero
*> rules: [GR-13.18.63.4-11, SR-13.18.63.3-8, GR-13.18.63.4-6,
*>    2002-GR-13.16.61.3-6, 2002-GR-13.16.61.3-8, 2014-GR-13.18.63.3-8,
*>    2014-GR-13.18.63.3-6, 2002-SR-13.16.61.2-17,
*>    2014-SR-13.18.63.2-18, SR-13.18.63.3-21]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.63.4 GR11: "General rules 1, 2, 3, 4, 5, 6, 7, 8, and 10
*> above apply." So these rules of the data-item format hold for the VALUE
*> clause of a table:
*> GR5: "the group area is initialized without consideration for the
*> individual elementary or group items contained within this group". The
*> six characters of each literal lie over G1 and G2 as they are written: a
*> compiler that gives each item a value of its own shows another image.
*> GR6: the initialization behaves as if the item of the DEPENDING phrase
*> "is set to the maximum number of occurrences". The content of an element
*> beyond the current number of occurrences is undefined (§2023:13.18.38.4
*> GR7), so the item of the DEPENDING phrase has the value 5, the maximum,
*> and it is described after the table: a compiler that initializes as many
*> elements as that item counts before it has its own value leaves the
*> later elements without theirs.
*> GR8: "When a numeric-edited data description includes the BLANK WHEN
*> ZERO clause and the VALUE clause uses either an alphanumeric or national
*> literal, the BLANK WHEN ZERO clause has no effect on initialization." Z
*> (1) is 000: a compiler that blanks it shows spaces, as the MOVE of zero
*> to Z (2) does.
*> §2002:13.16.61.3 GR5, GR6 and GR8 and §2014:13.18.63.3 GR5, GR6 and GR8
*> say the same of format 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVGROUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R1.
    05  G OCCURS 2 VALUES "ABCDEF" "GH12IJ" FROM (1).
        10  G1 PIC X(3).
        10  G2.
            15  G2A PIC X.
            15  G2B PIC X(2).
01  R2.
    05  T PIC X(2) OCCURS 1 TO 5 DEPENDING ON N
        VALUES "PQ" "RS" FROM (1) TO (5).
01  N PIC 9 VALUE 5.
01  R3.
    05  Z PIC ZZ9 BLANK WHEN ZERO OCCURS 2 VALUES "000" FROM (1).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "[" G1 (1) "][" G2A (1) "][" G2B (1) "]"
    DISPLAY "[" G1 (2) "][" G2A (2) "][" G2B (2) "]"
    DISPLAY "[" T (1) "][" T (2) "][" T (3) "][" T (4) "][" T (5) "]"
    MOVE 0 TO Z (2)
    DISPLAY "[" Z (1) "][" Z (2) "]"
    STOP RUN.
