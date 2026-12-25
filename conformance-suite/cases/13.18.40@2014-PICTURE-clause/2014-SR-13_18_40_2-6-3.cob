*>--- conformance-case
*> id: 2014-SR-13_18_40_2-6-3
*> rules: [2014-SR-13.18.40.2-6, SR-13.18.40.3-6]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: 2014-SR-13_18_40_2-6-2
*> source-format: free
*>---
*> §2023:13.18.40.3 SR6 (§2014:13.18.40.2 SR6): the repetition factor may be a
*> constant-name, "in which case the length of the integer, not the length of
*> the constant-name, is counted toward the maximum number of characters in
*> character-string-1", which is 63 (SR4).
*> N is 333, so X(N) counts as X(333), 6 characters, and with the 58 other X the
*> string has 64. Counted with the name it has 62.
*> A compiler that counts the constant-name, or nothing, for the integer takes it.
IDENTIFICATION DIVISION.
PROGRAM-ID. RF3517.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N CONSTANT AS 333.
01 A PIC X(N)XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
