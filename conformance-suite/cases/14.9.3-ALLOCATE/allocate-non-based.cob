*>--- conformance-case
*> id: allocate-non-based
*> rules: [2002-SR-14.8.3.2-1, 2014-SR-14.9.3.2-1, SR-14.9.3.3-1,
*>    FMT-14.9.3.2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: allocate-non-based-ok
*> source-format: free
*>---
*> §2023:14.9.3.3 (§2014:14.9.3.2, §2002:14.8.3.2) SR1: the data item
*> referenced by data-name-1 shall be described with the BASED clause. W
*> is not. The control makes it based. Fails if the marked line is
*> accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT01.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(5).
01 P USAGE POINTER.
PROCEDURE DIVISION.
MAIN.
    ALLOCATE W RETURNING P.  *> <<
    STOP RUN.
