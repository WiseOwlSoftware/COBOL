*>--- conformance-case
*> id: pb1507-function-without-end-marker
*> rules: [FMT-10.6.1, 2014-FMT-10.6.1, 2002-FMT-10.5.1]
*> flag: {kind: syntax, at: {from: 2002}, unclosed: "the definition of
*>    the function FNE1507 has no END FUNCTION"}
*> control: pb1507-function-without-end-marker-control
*> source-format: free
*>---
*> The format of a function-definition (§2002:10.5.1, §2014:10.6.1, §2023:10.6.1) ends in END FUNCTION
*> user-function-name-1 without brackets; the END PROGRAM of a program-definition stands in brackets. The function is
*> the only source unit, so no rule on end markers but the format asks for one.
*> Fails if a compiler takes the end marker of the last function as optional, as it is for a program.
IDENTIFICATION DIVISION. *> <<
FUNCTION-ID. FNE1507.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R.
    MOVE 1 TO R
    GOBACK.
