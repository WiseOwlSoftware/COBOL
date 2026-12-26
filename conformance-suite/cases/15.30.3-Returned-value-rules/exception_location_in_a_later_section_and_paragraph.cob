*>--- conformance-case
*> id: exception_location_in_a_later_section_and_paragraph
*> rules: [RV-15.30.3-2, RV-15.31.3-2, 2002-RV-15.25.2-2, 2002-RV-15.26.2-2,
*>    2014-RV-15.27.2-2, 2014-RV-15.28.2-2]
*> accept: {from: 2002}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:15.30.3 RV2 b) 2. (§2023:15.31.3, §2014:15.27.2 and 15.28.2, §2002:15.25.2 and 15.26.2 likewise): "The
*> procedure-name of the procedure that contains the statement as follows": "If there is a paragraph-name, the
*> paragraph-name is appended and, if the paragraph is within a section, the section-name of the section containing
*> the paragraph is appended prefixed by the alphanumeric characters ' OF '".
*> The STRING statement overflows in B-2, the second paragraph of the second section of three; the functions are
*> referenced in C-1 of the third section.
*> Fails if the location names the first paragraph or section of the program (A-1, A-S), the first paragraph of the
*> section (B-1), or the procedure that references the function (C-1 OF C-S).
>>TURN EC-OVERFLOW-STRING CHECKING ON WITH LOCATION
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCLATER.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC X(3).
01 LOC PIC X(80).
PROCEDURE DIVISION.
A-S SECTION.
A-1.
    DISPLAY "A-1".
A-2.
    DISPLAY "A-2".
B-S SECTION.
B-1.
    DISPLAY "B-1".
B-2.
    STRING "ABCDEFG" DELIMITED BY SIZE INTO R
        ON OVERFLOW DISPLAY "OVERFLOW IN B-2"
    END-STRING.
C-S SECTION.
C-1.
    MOVE FUNCTION EXCEPTION-LOCATION TO LOC.
    DISPLAY "LOCATION   " LOC (1:21).
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) TO LOC.
    DISPLAY "LOCATION-N " LOC (1:21).
    STOP RUN.
