*>--- conformance-case
*> id: allocate-chars-no-returning
*> rules: [2002-SR-14.8.3.2-2, 2014-SR-14.9.3.2-2, SR-14.9.3.3-2,
*>    FMT-14.9.3.2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: allocate-chars-no-returning-ok
*> source-format: free
*>---
*> §2023:14.9.3.3 (§2014:14.9.3.2, §2002:14.8.3.2) SR2: where
*> data-name-1 is not specified, the RETURNING phrase shall be
*> specified. The control writes it. Fails if the marked line is
*> accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P USAGE POINTER.
PROCEDURE DIVISION.
MAIN.
    ALLOCATE 10 CHARACTERS.  *> <<
    STOP RUN.
