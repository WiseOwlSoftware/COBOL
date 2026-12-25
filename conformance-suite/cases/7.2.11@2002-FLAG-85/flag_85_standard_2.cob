*>--- conformance-case
*> id: flag_85_standard_2
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_standard_2_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 j: "if STANDARD-2 is specified in an ALPHABET
*> clause in the SPECIAL-NAMES paragraph, the ALPHABET clause shall be
*> flagged." The directive stands between two clauses of the paragraph
*> (§2002:7.2.11.2 SR1).
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85S2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET A0 IS NATIVE
>>FLAG-85 STANDARD-2 ON
    ALPHABET A1 IS STANDARD-2 *> <<
    .
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X VALUE "X".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY X
    STOP RUN.
