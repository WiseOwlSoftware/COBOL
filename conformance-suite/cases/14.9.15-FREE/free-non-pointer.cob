*>--- conformance-case
*> id: free-non-pointer
*> rules: [2002-SR-14.8.14.2-1, 2014-SR-14.9.14.2-1, SR-14.9.15.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: free-non-pointer-ok
*> source-format: free
*>---
*> §2023:14.9.15.3 SR1 (§2014:14.9.14.2, §2002:14.8.14.2): data-name-1
*> shall be of category data-pointer. W is alphanumeric. The control
*> makes it a data pointer. Fails if the marked line is accepted in
*> silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT04.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(5).
PROCEDURE DIVISION.
MAIN.
    FREE W.  *> <<
    STOP RUN.
