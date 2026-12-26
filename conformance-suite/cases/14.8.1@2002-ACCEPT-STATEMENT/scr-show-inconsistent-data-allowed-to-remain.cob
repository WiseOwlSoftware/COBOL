*>--- conformance-case
*> id: scr-show-inconsistent-data-allowed-to-remain
*> rules: [2002-GR-14.8.1.3-21, 2014-GR-14.9.1.3-21, GR-14.9.1.4-21]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-inconsistent-data-allowed-to-remain.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR21: "If inconsistent data is entered into a screen item and allowed by the implementor to remain
*> there, the EC-DATA-INCOMPATIBLE exception condition is set to exist. If consistent data was entered into one or
*> more screen fields, these fields are transferred as specified in General rule 22, but the fields with inconsistent
*> data are not transferred. The ACCEPT statement results in an unsuccessful completion, and execution proceeds as
*> specified in General rule 25."
*> Whether the data may remain is the implementor's (§2002:14.8.1.3 GR20: "It is implementor-defined whether
*> inconsistent data causes the EC-DATA-INCOMPATIBLE exception condition to exist or whether the system indicates an
*> error until consistent data is entered or until execution of the ACCEPT statement is terminated."); what follows
*> when it remains is not. The program prints one line on an implementation of either choice.
*> The screen: an alphanumeric item of two characters with AUTO, then a numeric-edited item of ten (PIC 9B(9)) that
*> shows 7 and whose data goes to WS-N, which holds 55. GR20: "If the screen item is numeric-edited, the entered data
*> shall be acceptable as an argument to the NUMVAL-C function". The keys: OK fills the first item and AUTO takes the
*> cursor to the second, + is keyed there, then the enter key; after it the lines 1, 11, 111, 1111, 11111 and 111111.
*> A sign with no digit is no argument of NUMVAL-C, whose format has a digit (§2002:15.55.2); §2002:15.76.3 RV1
*> names such a string: "argument-1 contains valid characters but is incomplete, such as the string ' +.'". The data
*> is incomplete, so one more digit makes it consistent wherever it lands, before the sign, over it or after it, and
*> no key that erases a character is needed: "Any data keyed by the operator is assigned to the current screen item"
*> (§2002:9.2.6 p1).
*> THE BRANCH THAT SHOWS THE RULE. Where the data may remain, the ACCEPT ends with it: the CRT status is 8001
*> (§2002:9.2.3 GRL2.3: "The ACCEPT screen statement was unsuccessful because inconsistent data was entered into a
*> screen item and allowed to remain there"), ON EXCEPTION is executed (§2002:14.8.1.3 GR25: "If the ON EXCEPTION
*> phrase is specified in the ACCEPT statement, control is transferred to imperative-statement-1"), WS-A holds OK,
*> the consistent field, and WS-N still holds 55, the field with inconsistent data not being transferred. The
*> checking of the condition is on, because without it "the implementor defines whether or not execution will
*> continue, how it will continue, and how any receiving operands are affected" (§2002:14.5.12.1.2 GR5) and "the
*> exception condition will not be raised" (§2002:14.5.12.1 p8). With it the fatal condition is processed by the
*> phrase (§2002:14.5.12.1.2 GR1). §2002:14.5.12.1 p4: "the last exception status is set to indicate that exception
*> condition", so FUNCTION EXCEPTION-STATUS gives EC-DATA-INCOMPATIBLE (§2002:15.28.2 RV1).
*> THE OTHER BRANCH. Where the operator has to correct the data (the note of §2002:9.2.3 GRL2.3: "On some
*> implementations, this will not occur because the operator is forced to correct the data before execution will
*> continue."), or where the key + is refused or put before the 7, a digit of the later lines or the 7 makes the field
*> consistent and an enter key ends the ACCEPT: the CRT status is 0000, NOT ON EXCEPTION is executed (§2002:14.8.1.3
*> GR24) and the field is transferred (§2002:14.8.1.3 GR22), so WS-N holds a number made of the digits 7 and 1,
*> neither 0 nor the 55 it held. There the line holds and nothing of general rule 21 is shown. WiseOwl COBOL with
*> these keys is of that kind: it refuses the enter key while the field is inconsistent, and
*> conformance-suite/wiseowl/cases/9.2.3-CRT-status/scr-dump-inconsistent-data-8001 pins its status 8001.
*> Fails if a compiler lets the inconsistent data remain and transfers that field (WS-N becomes 0), does not transfer
*> the consistent field, executes NOT ON EXCEPTION, does not set the exception condition, or reports 0000 with the
*> field not transferred or transferred as zero.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:14.9.1.3 GR20, GR21, GR22, GR24 and GR25, §2014:9.2.3 GRL2.3,
*> §2014:9.2.6 p1, §2014:14.6.12.1 p4 and p8, §2014:14.6.12.1.2 GR1 and GR5, §2014:15.30.2 RV1, §2014:15.87.3 RV1;
*> §2023:14.9.1.4 GR20, GR21, GR22, GR24 and GR25, §2023:9.2.3 GR3, §2023:9.2.6 p1, §2023:14.6.13.1.1 p5 and p9,
*> §2023:14.6.13.1.3 GR1 and GR8, §2023:15.33.3 RV1, §2023:15.94.4 RV1.
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWINCON.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-A PIC X(2) VALUE "??".
01  WS-I PIC 9 VALUE 7.
01  WS-N PIC 9(9) VALUE 55.
01  WS-W PIC X(3) VALUE SPACES.
01  EC-1 PIC X(31) VALUE SPACES.
01  WS-V PIC X(6) VALUE "BROKEN".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) TO WS-A AUTO.
    05  LINE 2 COLUMN 1 PIC 9B(9) FROM WS-I TO WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION
            MOVE "EXC" TO WS-W
            MOVE FUNCTION EXCEPTION-STATUS TO EC-1
        NOT ON EXCEPTION MOVE "NOT" TO WS-W
    END-ACCEPT
    EVALUATE TRUE
        WHEN WS-CRT = "8001"
            IF WS-W = "EXC" AND WS-A = "OK" AND WS-N = 55
                    AND EC-1 = "EC-DATA-INCOMPATIBLE"
                MOVE "KEPT" TO WS-V
            END-IF
        WHEN WS-CRT = "0000"
            IF WS-W = "NOT" AND WS-N NOT = 0 AND WS-N NOT = 55
                MOVE "KEPT" TO WS-V
            END-IF
    END-EVALUATE
    MOVE SPACES TO RESULT-LINE
    STRING "INCONSISTENT DATA RULE " WS-V DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
