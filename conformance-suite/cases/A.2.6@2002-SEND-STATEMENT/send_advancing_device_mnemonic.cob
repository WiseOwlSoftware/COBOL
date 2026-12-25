*>--- conformance-case
*> id: send_advancing_device_mnemonic
*> rules: [2002-SR-A.2.6.2-5]
*> flag: {kind: syntax, at: [2002]}
*> control: send_advancing_a_name_of_no_feature_control
*> requires: [A.3-37, communication-facility-removed-2014]
*> source-format: free
*>---
*> §2002:A.2.6.2 SR5: "When mnemonic-name-1 is specified, the name is
*> associated with a feature-name specified by the implementor." OUT-DEV is a
*> mnemonic-name of SPECIAL-NAMES too, but of a device-name. The control has
*> the mnemonic-name of a feature-name there.
*> Fails if every mnemonic-name is taken for the name of a feature.
IDENTIFICATION DIVISION.
PROGRAM-ID. SENDADVD.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SUITE-DISPLAY-DEVICE IS OUT-DEV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 M PIC X(5) VALUE "HELLO".
01 WS-SEND PIC X VALUE "N".
COMMUNICATION SECTION.
CD XC FOR OUTPUT
    DESTINATION COUNT IS OC
    TEXT LENGTH IS OL
    STATUS KEY IS OK
    DESTINATION TABLE OCCURS 1 TIMES
    ERROR KEY IS OE
    SYMBOLIC DESTINATION IS OD.
PROCEDURE DIVISION.
MAIN-P.
    IF WS-SEND = "Y"
        MOVE 5 TO OL
        SEND XC FROM M WITH EMI AFTER ADVANCING OUT-DEV *> <<
    END-IF
    DISPLAY "OK"
    STOP RUN.
