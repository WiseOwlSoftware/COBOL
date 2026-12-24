*>--- conformance-case
*> id: receive_length_item_2023
*> rules: [SR-14.9.31.3-3]
*> accept: {from: 2023}
*> requires: [A.3-4, A.3-15, A.3-23]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.31.3 SR3: "Data-name-2 shall be an integer data item of the class numeric." The item is of usage display with and
*> without a sign, binary, packed-decimal and national. No message is sent to this run unit, so no RECEIVE is executed.
*> Fails if the compiler refuses an integer numeric item of one of these descriptions.
IDENTIFICATION DIVISION.
PROGRAM-ID. RCVLEN23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T USAGE MESSAGE-TAG.
01 M PIC X(8).
01 L1 PIC 9(4).
01 L2 PIC S9(4) SIGN IS LEADING SEPARATE.
01 L3 PIC 9(4) USAGE BINARY.
01 L4 PIC 9(4) USAGE PACKED-DECIMAL.
01 L5 PIC 9(4) USAGE NATIONAL.
01 F PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-P.
    IF F = "Y"
        RECEIVE FROM T GIVING M L1 END-RECEIVE
        RECEIVE FROM T GIVING M L2 END-RECEIVE
        RECEIVE FROM T GIVING M L3 END-RECEIVE
        RECEIVE FROM T GIVING M L4 END-RECEIVE
        RECEIVE FROM T GIVING M L5 END-RECEIVE
    END-IF
    DISPLAY "TRANSLATED"
    STOP RUN.
