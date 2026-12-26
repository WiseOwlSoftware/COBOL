*>--- conformance-case
*> id: flag_14_literal_without_length
*> rules: [GR-7.3.15.4-4]
*> accept: {from: 2023}
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 k: "A figurative constant specified in the VALUE clause of a data item with no specified length shall be
*> flagged." The length of an item with a DYNAMIC LENGTH clause "can vary" (§2023:13.18.19.4 GR1): the description
*> specifies none.
*> The value is a literal that is no figurative constant.
*> The control of flag_14_figurative_constant_without_length, which fails when the
*> marked line is flagged here too.
IDENTIFICATION DIVISION.
PROGRAM-ID. F14FCLC.
DATA DIVISION.
WORKING-STORAGE SECTION.
>>FLAG-14 VALUE-FIG-CON-LENGTH ON
01 C PIC X DYNAMIC LENGTH VALUE "ab". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "[" C "]"
    STOP RUN.
