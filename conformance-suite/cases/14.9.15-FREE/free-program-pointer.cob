*>--- conformance-case
*> id: free-program-pointer
*> rules: [2002-SR-14.8.14.2-1, 2014-SR-14.9.14.2-1, SR-14.9.15.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: free-non-pointer-ok
*> source-format: free
*>---
*> §2023:14.9.15.3 SR1 (§2014:14.9.14.2 SR1, §2002:14.8.14.2 SR1): "The
*> data item referenced by data-name-1 shall be of category
*> data-pointer." W is of class pointer and of category program-pointer.
*> The control makes it a data pointer. Fails in a compiler that asks for
*> the class pointer and not for the category.
IDENTIFICATION DIVISION.
PROGRAM-ID. FREEPGPT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MAIN.
    FREE W.  *> <<
    STOP RUN.
