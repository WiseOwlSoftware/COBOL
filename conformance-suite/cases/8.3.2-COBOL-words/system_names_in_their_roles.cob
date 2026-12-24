*>--- conformance-case
*> id: system_names_in_their_roles
*> rules: [GR-8.3.2.3.1-p2, GR-8.3.2.3.1-p3]
*> accept: {from: 2023}
*> requires: [A.3-37]
*> source-format: free
*> files: [LISTING.cpy]
*>---
*> §2023:8.3.2.3.1: "The types of system-names are", among others, computer-name, device-name, feature-name, switch-name and
*> text-name. "Within an implementation, a given system-name shall not belong to more than one of the following types of
*> system-names: device-name, feature-name, and switch-name." The names are the implementor's: the harness writes one for each
*> SUITE- word. In the implementor-names clause (§2023:12.3.7.2) nothing but the name itself tells which of the three types it
*> is, so each of the three gives its mnemonic-name the one use of its own type: the feature in WRITE ADVANCING, the device in
*> DISPLAY UPON, the switch in SET. After SET ON the ON condition alone is true, after SET OFF the OFF condition alone.
*> Fails if a name is not of the type that the clause and the statement need, or is taken for one of another type.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8SYS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER.
OBJECT-COMPUTER. SUITE-COMPUTER.
SPECIAL-NAMES.
    SUITE-SWITCH IS SW ON STATUS IS SW-ON OFF STATUS IS SW-OFF
    SUITE-FEATURE IS FEAT
    SUITE-DISPLAY-DEVICE IS DEV.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23C8SY" FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(5).
WORKING-STORAGE SECTION.
01 FS PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    COPY LISTING.
    DISPLAY "DEVICE" UPON DEV
    SET SW TO ON
    IF SW-ON AND NOT SW-OFF DISPLAY "SWITCH ON" ELSE DISPLAY "SWITCH WRONG" END-IF
    SET SW TO OFF
    IF SW-OFF AND NOT SW-ON DISPLAY "SWITCH OFF" ELSE DISPLAY "SWITCH WRONG" END-IF
    OPEN OUTPUT F
    MOVE "ABCDE" TO R
    WRITE R AFTER ADVANCING FEAT
    IF FS(1:1) = "0" DISPLAY "FEATURE" ELSE DISPLAY "FEATURE WRONG" END-IF
    CLOSE F
    STOP RUN.
