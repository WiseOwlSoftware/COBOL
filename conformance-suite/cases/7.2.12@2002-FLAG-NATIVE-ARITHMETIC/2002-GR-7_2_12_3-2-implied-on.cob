*>--- conformance-case
*> id: 2002-GR-7_2_12_3-2-implied-on
*> rules: [2002-GR-7.2.12.3-2, 2014-GR-7.3.13.3-2, 2002-GR-7.2.12.3-4,
*>    2014-GR-7.3.13.3-4, 2002-FMT-7.2.12.1, 2014-FMT-7.3.13.1]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: 2002-GR-7_2_12_3-4
*> requires: [A.3-16, arithmetic-standard-2002]
*> source-format: free
*>---
*> §2002:7.2.12.3 GR2: "If standard arithmetic has been specified or
*> implied for the source unit and ON is explicitly or implicitly
*> specified, flagging is enabled for any operation that uses or has the
*> potential to use native arithmetic." The directive stands alone, so
*> ON is implied. An operand of usage binary-long makes "the techniques
*> used ... those specified for native arithmetic" (§2002:8.8.1.3). The
*> control has ARITHMETIC IS NATIVE, where nothing is flagged (GR4).
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6FNA2.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE 7.
01 R PIC 99 VALUE 0.
01 R-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "START"
>>FLAG-NATIVE-ARITHMETIC
    ADD B TO R *> <<
    MOVE R TO R-E
    DISPLAY R-E
    STOP RUN.
