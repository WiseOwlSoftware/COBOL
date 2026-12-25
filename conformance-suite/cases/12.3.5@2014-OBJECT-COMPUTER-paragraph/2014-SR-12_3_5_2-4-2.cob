*>--- conformance-case
*> id: 2014-SR-12_3_5_2-4-2
*> rules: [2014-SR-12.3.5.2-4, 2002-SR-12.2.5.2-4, SR-12.3.6.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: 2002-SR-12_2_5_2-4
*> source-format: free
*>---
*> §2014:12.3.5.2 SR4 (§2002:12.2.5.2 SR4, §2023:12.3.6.3 SR4): "If neither computer-name-1 nor any of the optional clauses is
*> specified, the second period in the general format may be omitted."
*> No computer-name is written, but a clause is. The period after it is missing, so the paragraph runs into the
*> header that follows it; the header stands on the same line, so that line is the place whatever a compiler finds there.
*> A compiler that looks at the computer-name only accepts the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. S19CLO.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS REV SPECIAL-NAMES. *> <<
    ALPHABET REV IS "B" "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "RUN"
    STOP RUN.
