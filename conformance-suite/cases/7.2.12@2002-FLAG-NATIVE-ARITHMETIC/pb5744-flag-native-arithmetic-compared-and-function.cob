*>--- conformance-case
*> id: pb5744-flag-native-arithmetic-compared-and-function
*> rules: [2002-GR-7.2.12.3-1, 2014-GR-7.3.13.3-1, 2002-GR-7.2.12.3-2,
*>    2014-GR-7.3.13.3-2]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_native_arithmetic_function_control
*> requires: [A.3-16, arithmetic-standard-2002]
*> source-format: free
*>---
*> §2002:7.2.12.3 GR2: "If standard arithmetic has been specified or
*> implied for the source unit and ON is explicitly or implicitly
*> specified, flagging is enabled for any operation that uses or has the
*> potential to use native arithmetic." The operation is no statement
*> but a numeric function whose argument has the usage binary-long. An
*> operand of usage binary-long makes "the techniques used ... those
*> specified for native arithmetic" (§2002:8.8.1.3).
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5744FN.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE -3.
01 R PIC 99 VALUE 0.
01 R-E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "START"
>>FLAG-NATIVE-ARITHMETIC ON
    MOVE FUNCTION ABS(B) TO R *> <<
    MOVE R TO R-E
    DISPLAY R-E
    STOP RUN.
