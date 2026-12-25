*>--- conformance-case
*> id: initialize_spaces_fill_a_numeric_item
*> rules: [GR-11.9.10.4-5]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:11.9.10.4 GR5 e: "If SPACES is specified, the alphanumeric space is the specified-fill-character", and §2023:14.6.2.3.2:
*> "the storage allocated for the implied or associated sections is set to the specified-fill-character". So each of the three
*> characters of the numeric item N, which has no VALUE clause, is a space: N is not numeric and its group is three spaces. An
*> initial value taken from the category of N would be zeros. V has a VALUE clause, which takes effect after the fill.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23INSPN.
OPTIONS.
    INITIALIZE ALL TO SPACES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 N PIC 9(3).
01 H.
   05 V PIC 9(3) VALUE 7.
PROCEDURE DIVISION.
MAIN-P.
    IF N IS NUMERIC DISPLAY "N IS NUMERIC" ELSE DISPLAY "N IS NOT NUMERIC" END-IF
    DISPLAY "[" G "]"
    DISPLAY "[" H "]"
    STOP RUN.
END PROGRAM S23INSPN.
