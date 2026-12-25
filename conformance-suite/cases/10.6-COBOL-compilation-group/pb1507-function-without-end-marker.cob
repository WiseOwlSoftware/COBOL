*>--- conformance-case
*> id: pb1507-function-without-end-marker
*> rules: [FMT-10.6.1, 2014-FMT-10.6.1, 2002-FMT-10.5.1]
*> flag: {kind: syntax, at: {from: 2002}, unclosed: "the function definition has no END FUNCTION marker"}
*> control: pb1507-function-without-end-marker-control
*> source-format: free
*>---
*> §2023:10.6.1 (§2014:10.6.1, §2002:10.5.1): the format of a function-definition prints "END FUNCTION
*> user-function-name-1." without brackets, where that of a program-definition has END PROGRAM in brackets. The function
*> is the last source unit of the group and contains none, so the rule on the source units that need an end marker
*> (§2023:10.7.3 SR1) does not ask for one: only the format does.
*> Fails if the end marker of a function is optional, as that of a program is.
IDENTIFICATION DIVISION.
PROGRAM-ID. FNE1507M.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RAN"
    STOP RUN.
END PROGRAM FNE1507M.
IDENTIFICATION DIVISION. *> <<
FUNCTION-ID. FNE1507.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R.
MAIN-P.
    MOVE 1 TO R
    GOBACK.
