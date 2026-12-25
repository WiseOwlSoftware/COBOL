*>--- conformance-case
*> id: suite14_flag_native_arithmetic_contained_program
*> rules: [2014-GR-7.3.13.3-1, 2002-GR-7.2.12.3-1, 2002-GR-7.2.12.3-2,
*>    2014-GR-7.3.13.3-2]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_native_arithmetic_contained_program_control
*> requires: [A.3-16, arithmetic-standard-2002]
*> source-format: free
*>---
*> §2014:7.3.13.3 GR1: "The implementor shall provide a warning
*> mechanism that flags the use of native arithmetic when ARITHMETIC IS
*> STANDARD has been specified or implied for the source unit." The
*> containing program specifies ARITHMETIC IS STANDARD, which applies to
*> the contained program too. An operand of usage binary-long makes "the
*> techniques used ... those specified for native arithmetic"
*> (§2002:8.8.1.3).
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. W4S264M.
OPTIONS.
    ARITHMETIC IS STANDARD.
PROCEDURE DIVISION.
MAIN-P.
    CALL "W4S264M2"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. W4S264M2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE 7.
01 R PIC 99 VALUE 1.
01 RE PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "CONTAINED"
>>FLAG-NATIVE-ARITHMETIC ON
    ADD B TO R *> <<
    MOVE R TO RE
    DISPLAY RE.
END PROGRAM W4S264M2.
END PROGRAM W4S264M.
