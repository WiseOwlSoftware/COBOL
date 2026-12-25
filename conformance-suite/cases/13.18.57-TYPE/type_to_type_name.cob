*>--- conformance-case
*> id: type_to_type_name
*> rules: [2002-FMT-13.16.55.1, 2014-FMT-13.18.57.1, FMT-13.18.57.2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.57.2, format 1: TYPE TO type-name-1, where TO is an optional
*> word. The format is that of §2014:13.18.57.1 and §2002:13.16.55.1.
*> V and W have the type with the word and without it, each with storage of
*> its own.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPETO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T TYPEDEF.
    05  A PIC X(2).
    05  B PIC X(3).
01  V TYPE TO T.
01  W TYPE T.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "AB" TO A OF V
    MOVE "CDE" TO B OF V
    MOVE "12345" TO W
    DISPLAY "[" V "][" W "][" B OF W "]"
    STOP RUN.
