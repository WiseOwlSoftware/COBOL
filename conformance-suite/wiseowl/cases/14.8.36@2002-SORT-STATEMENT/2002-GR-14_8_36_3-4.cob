*>--- conformance-case
*> id: 2002-GR-14_8_36_3-4
*> rules: [2002-GR-14.8.36.3-4]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.36.3 GR4: "the order of return of these records or the relative order of the contents of these table
*> elements is undefined". WiseOwl COBOL's choice: the sort is stable, so table elements of equal keys keep the order
*> they had, with or without DUPLICATES. The elements of key 3 were A, then C. The row is ruled implementor-only
*> (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. SORTDUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T VALUE "3A1B3C2D3E".
   05 E OCCURS 5 TIMES.
      10 K PIC 9.
      10 D PIC X.
PROCEDURE DIVISION.
MAIN-PARA.
    SORT E ON ASCENDING KEY K
    DISPLAY T
    STOP RUN.
