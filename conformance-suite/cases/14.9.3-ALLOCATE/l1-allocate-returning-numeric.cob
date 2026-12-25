*>--- conformance-case
*> id: l1-allocate-returning-numeric
*> rules: [2002-SR-14.8.3.2-3, 2014-SR-14.9.3.2-3, SR-14.9.3.3-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: l1-allocate-returning-numeric-ok
*> source-format: free
*>---
*> §2023:14.9.3.3 (§2014:14.9.3.2, §2002:14.8.3.2) SR3: data-name-2
*> shall reference a data item of category data-pointer. L1N is numeric.
*> The control makes it a data pointer. Fails if the marked line is
*> accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. L1ALC01.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L1N PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    ALLOCATE 10 CHARACTERS RETURNING L1N.  *> <<
    STOP RUN.
