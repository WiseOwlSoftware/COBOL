*>--- conformance-case
*> id: 2002-GR-12_2_6_3-16
*> rules: [2002-GR-12.2.6.3-16, 2014-GR-12.3.6.3-16, GR-12.3.7.4-16]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.3 GR16: "Data-name-2 shall be updated during the execution of an ACCEPT screen statement as described in
*> 9.2.3, CRT status." The screen record has one input item and its LINE NUMBER is zero. §2002:13.16.33.3 GR14: "If the
*> explicit or implicit line number of a screen item is zero or exceeds the number of lines available for a terminal,
*> the EC-SCREEN-LINE-NUMBER exception condition is set to exist and that screen item does not take part in the
*> execution of the ACCEPT screen or DISPLAY screen statement". No input item is left, and the CRT status of that case
*> is a standard one, 8000. §2002:9.2.3: "The ACCEPT screen statement was unsuccessful because no input screen item was
*> located at a valid screen position". No operator is needed.
*> A compiler that does not store the CRT status displays XXXX, one that stores another value displays that value, and
*> one that takes the item as line 1 waits for input.
*> The later texts have the same rule: §2014:12.3.6.3 GR16, §2023:12.3.7.4 GR16.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRTUPD.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-CRT PIC X(4) VALUE "XXXX".
01 WS-LINE PIC 9(3) VALUE 0.
01 WS-IN PIC X(5) VALUE "KEEP ".
SCREEN SECTION.
01 SCR.
   05 LINE NUMBER IS WS-LINE COLUMN NUMBER IS 1 PIC X(5) USING WS-IN.
PROCEDURE DIVISION.
    ACCEPT SCR
        ON EXCEPTION
            DISPLAY "EXCEPTION " WS-CRT
        NOT ON EXCEPTION
            DISPLAY "NO EXCEPTION " WS-CRT
    END-ACCEPT
    DISPLAY "IN=" WS-IN
    STOP RUN.
