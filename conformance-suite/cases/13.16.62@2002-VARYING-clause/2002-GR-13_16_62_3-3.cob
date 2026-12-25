*>--- conformance-case
*> id: 2002-GR-13_16_62_3-3
*> rules: [2002-GR-13.16.62.3-3, 2014-GR-13.18.64.3-3, GR-13.18.64.4-3,
*>    FMT-13.16.2, 2002-FMT-13.14.1, 2014-FMT-13.16.1]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2002:13.16.62.3 GR3: "the content of data-name-1 is established for each repetition of the associated data item
*> during each stage of execution of the VALIDATE statement or each repetition of the report item". §2002:13.16.62.3
*> GR3a: "For the first occurrence, the value of arithmetic-expression-1 is moved to data-name-1. If the FROM phrase is
*> absent, 1 is moved to data-name-1". §2002:13.16.62.3 GR3b: "For the second and subsequent occurrences, the value of
*> arithmetic-expression-2 is added to data-name-1. If the BY phrase is absent, 1 is added to data-name-1". The
*> DESTINATION clause of a table of three occurrences stores each through both items: I runs FROM 2 BY 2, so the letters
*> go to positions 2, 4 and 6, and J has neither phrase, so they go to positions 1, 2 and 3.
*> A compiler that does not add the BY value, starts at 1 in spite of FROM, or gives both items one increment stores the
*> letters elsewhere. The repetition of a report item is not used here.
*> The later texts have the same rule: §2014:13.18.64.3 GR3, §2023:13.18.64.4 GR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. VARYDST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SRC.
   05 S PIC X OCCURS 3 TIMES VARYING I FROM 2 BY 2, J
      DESTINATION IS D (I) F (J).
01 DST VALUE "-------".
   05 D PIC X OCCURS 7 TIMES.
01 FLT VALUE "-------".
   05 F PIC X OCCURS 7 TIMES.
PROCEDURE DIVISION.
    MOVE "ABC" TO SRC
    VALIDATE SRC
    DISPLAY "FROM 2 BY 2 " DST
    DISPLAY "DEFAULTS    " FLT
    STOP RUN.
