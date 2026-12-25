*>--- conformance-case
*> id: send_advancing_a_name_of_no_feature
*> rules: [2002-SR-A.2.6.2-5]
*> flag: {kind: syntax, at: [2002]}
*> control: send_advancing_a_name_of_no_feature_control
*> requires: [communication-facility-removed-2014]
*> source-format: free
*>---
*> §2002:A.2.6.2 SR5: mnemonic-name-1 of the ADVANCING phrase is a name that
*> the SPECIAL-NAMES paragraph gives to a feature. MY-ALPHA is the name of an
*> alphabet.
IDENTIFICATION DIVISION.
PROGRAM-ID. SENDADV.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SUITE-SEND-FEATURE IS TOP-LINE
    ALPHABET MY-ALPHA IS NATIVE.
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
        SEND XC FROM M WITH EMI AFTER ADVANCING MY-ALPHA *> <<
    END-IF
    DISPLAY "OK"
    STOP RUN.
