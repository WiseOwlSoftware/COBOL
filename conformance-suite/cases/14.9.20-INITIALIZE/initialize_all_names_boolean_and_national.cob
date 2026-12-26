*>--- conformance-case
*> id: initialize_all_names_boolean_and_national
*> rules: [2002-GR-14.8.19.3-2, 2014-GR-14.9.19.3-2, GR-14.9.20.4-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.20.4 GR2 (§2014:14.9.19.3 GR2, §2002:14.8.19.3 GR2): "If ALL is specified in the VALUE phrase it is
*> as if all of the categories listed in category-name were specified." BOOLEAN, NATIONAL and NATIONAL-EDITED are
*> in that list, so the three items, which have a VALUE clause, get its value again (GR6 a). A compiler whose ALL
*> leaves one of them out keeps its content, and the line says OTHER.
IDENTIFICATION DIVISION.
PROGRAM-ID. INIALLBN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 B PIC 1(2) VALUE B"10".
   05 N PIC N(2) VALUE N"AB".
   05 M PIC N/N VALUE N"C/D".
PROCEDURE DIVISION.
MAIN-P.
    MOVE B"01" TO B
    MOVE N"XY" TO N
    MOVE N"XY" TO M
    PERFORM SHOW
    INITIALIZE G ALL TO VALUE
    PERFORM SHOW
    STOP RUN.
SHOW.
    IF B = B"10"
        DISPLAY "BOOLEAN VALUE"
    ELSE
        DISPLAY "BOOLEAN OTHER"
    END-IF
    IF N = N"AB"
        DISPLAY "NATIONAL VALUE"
    ELSE
        DISPLAY "NATIONAL OTHER"
    END-IF
    IF M = N"C/D"
        DISPLAY "NATIONAL-EDITED VALUE"
    ELSE
        DISPLAY "NATIONAL-EDITED OTHER"
    END-IF.
