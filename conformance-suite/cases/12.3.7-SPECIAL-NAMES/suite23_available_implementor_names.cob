*>--- conformance-case
*> id: suite23_available_implementor_names
*> rules: [SR-12.3.7.3-8, FMT-12.3.7.2, 2014-FMT-12.3.6.1, 2002-SR-12.2.6.2-8, 2014-SR-12.3.6.2-8]
*> accept: {from: 2002}
*> requires: [A.3-37]
*> source-format: free
*>---
*> §2023:12.3.7.3 SR8: "The implementor shall specify the names that are available for switch-name-1, feature-name-1, and
*> device-name-1."
*> The names SUITE-SWITCH, SUITE-FEATURE, SUITE-DISPLAY-DEVICE and SUITE-ACCEPT-DEVICE stand for names that the implementor
*> under test has specified; the harness writes them. Each is available in its place of the paragraph, and the
*> mnemonic-name that it gets has the use of its kind: the switch is set on and off by SET and read by its
*> condition-names, the feature is an operand of WRITE ... ADVANCING, and the display device receives a DISPLAY ... UPON.
*> The mnemonic-name of the input device is the operand of an ACCEPT statement that is not executed. Refused
*> uses are shown by the flag tests pb862-unavailable-device-name and suite14-feature-mnemonic-in-accept.
*> Fails if a specified name is refused in its place, or if its mnemonic-name has not the use of its kind.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23NAMS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SUITE-SWITCH IS SW-ONE ON STATUS IS SW-ON OFF STATUS IS SW-OFF
    SUITE-FEATURE IS TOP-LINE
    SUITE-DISPLAY-DEVICE IS OUT-DEV
    SUITE-ACCEPT-DEVICE IS IN-DEV.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23NAMS.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(5).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
01 ANSWER PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-P.
    SET SW-ONE TO ON
    PERFORM SHOW-SWITCH
    SET SW-ONE TO OFF
    PERFORM SHOW-SWITCH
    OPEN OUTPUT F
    MOVE "ABCDE" TO F-REC
    WRITE F-REC AFTER ADVANCING TOP-LINE
    DISPLAY "FEATURE " ST
    CLOSE F
    DISPLAY "DISPLAY DEVICE" UPON OUT-DEV
    IF ANSWER = "Y"
        ACCEPT ANSWER FROM IN-DEV
    END-IF
    STOP RUN.
SHOW-SWITCH.
    IF SW-ON AND NOT SW-OFF
        DISPLAY "SWITCH ON"
    END-IF
    IF SW-OFF AND NOT SW-ON
        DISPLAY "SWITCH OFF"
    END-IF.
