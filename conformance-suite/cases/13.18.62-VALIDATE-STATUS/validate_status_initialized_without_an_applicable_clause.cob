*>--- conformance-case
*> id: validate_status_initialized_without_an_applicable_clause
*> rules: [GR-13.18.62.4-6, 2014-GR-13.18.62.3-6, 2002-GR-13.16.60.3-6]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:13.18.62.4 GR6: when neither an ERROR nor a NO ERROR phrase of the
*> entry takes effect and identifier-2 is an operand of the VALIDATE
*> statement, "the data item is initialized by the execution of an implicit
*> INITIALIZE statement without the VALUE or REPLACING phrases; otherwise,
*> the data item remains unchanged". The rule is GR6 of §2014:13.18.62.3
*> and §2002:13.16.60.3.
*> The entries have an ERROR phrase alone and N is valid, so none takes
*> effect: S1 is zero and not its VALUE 42, S2 is spaces and not VV. M is
*> not an operand of the first statement: S3 stays WW until the second one
*> validates M. A compiler that leaves the items, or gives them their
*> VALUE, shows S1 NOT ZERO and VV.
IDENTIFICATION DIVISION.
PROGRAM-ID. VSTINIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  N PIC 9 VALUE 5.
01  M PIC 9 VALUE 5.
01  S1 PIC 99 VALUE 42 VALIDATE-STATUS 7 WHEN ERROR FOR N.
01  S2 PIC X(2) VALUE "VV" VALIDATE-STATUS "E" WHEN ERROR FOR N.
01  S3 PIC X(2) VALUE "WW" VALIDATE-STATUS "E" WHEN ERROR FOR M.
PROCEDURE DIVISION.
MAIN-P.
    VALIDATE N
    IF S1 = 0 DISPLAY "S1 ZERO" ELSE DISPLAY "S1 NOT ZERO" END-IF
    DISPLAY "[" S2 "][" S3 "]"
    VALIDATE M
    DISPLAY "[" S3 "]"
    STOP RUN.
