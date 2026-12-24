*>--- conformance-case
*> id: 2002-GR-14_8_10_3-10
*> rules: [2002-GR-14.8.10.3-10]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.10.3 GR10: "If vertical positioning is not applicable on the hardware device, the vertical positioning
*> shall be ignored." §2002:14.8.10.3 GR7: "the implementor's standard display device is used". WiseOwl COBOL's choice:
*> that device is the standard output, a stream of lines with no vertical position; a DISPLAY starts at the next
*> character of the stream and ends the line unless it has WITH NO ADVANCING. The row is ruled implementor-only
*> (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. DSPVPOS.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "LINE1"
    DISPLAY "LI" WITH NO ADVANCING
    DISPLAY "NE2"
    DISPLAY "LINE3"
    STOP RUN.
