*>--- conformance-case
*> id: add_corresponding_national_and_strong_groups
*> rules: [2002-SR-14.8.2.2-6, 2014-SR-14.9.2.2-6, SR-14.9.2.3-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.2.3 SR6 (§2014:14.9.2.2 SR6, §2002:14.8.2.2 SR6): identifier-4 and identifier-5 shall be
*> alphanumeric, national or strongly-typed group items (from 2014 also variable-length groups) "and shall not be
*> described with level-number 66."
*> National groups and strongly-typed groups are written as identifier-4 and identifier-5: 7 + 2 is 9 and 3 + 5
*> is 8.
*> A compiler that takes alphanumeric groups only does not translate the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACNSG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N1 GROUP-USAGE NATIONAL.
   05 Q PIC 9(3) VALUE 7.
01 N2 GROUP-USAGE NATIONAL.
   05 Q PIC 9(3) VALUE 2.
01 ST TYPEDEF STRONG.
   05 S PIC 9(3).
01 S1 TYPE ST.
01 S2 TYPE ST.
01 E PIC ZZ9.
PROCEDURE DIVISION.
M-P.
    ADD CORRESPONDING N1 TO N2
    MOVE Q OF N2 TO E
    DISPLAY "NATIONAL " E
    MOVE 3 TO S OF S1
    MOVE 5 TO S OF S2
    ADD CORRESPONDING S1 TO S2
    MOVE S OF S2 TO E
    DISPLAY "STRONG " E
    STOP RUN.
