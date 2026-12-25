*>--- conformance-case
*> id: max_national_result_to_an
*> rules: [GR-15.2-3, 2014-RV-15.6-T22.49, 2014-GR-15.2-3, 2002-GR-15.1-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the class of the function follows from its arguments, and the MOVE
*>    statement's rules on the categories are syntax rules"}
*> control: max_national_result_to_an-control
*> source-format: free
*>---
*> §2014:15.2 GR3 (§2002:15.1 GR3, §2023:15.2 GR3): national functions "are of the class and category national". MAX of
*> national arguments is a national function, and a national sending operand is not moved to an alphanumeric receiving
*> item: the table of permissible moves has No for it. The control moves the value to a national item. Fails if the
*> value of a national function is taken for alphanumeric data.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGV54.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N1 PIC N(3) VALUE N"ABC".
01 W-X PIC X(6).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION MAX(W-N1 W-N1) TO W-X. *> <<
    STOP RUN.
