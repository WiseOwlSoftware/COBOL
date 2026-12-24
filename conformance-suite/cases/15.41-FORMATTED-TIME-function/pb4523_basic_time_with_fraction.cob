*>--- conformance-case
*> id: pb4523_basic_time_with_fraction
*> rules: [RV-15.41.4-1, RV-15.79.4-1, RV-15.92.4-1, GR-15.3.3.2-p1, 2014-GR-15.3.1.2.1.2-p1, 2014-RV-15.37.3-1,
*>    2014-RV-15.74.3-1, 2014-RV-15.85.3-1]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4523, PB4613. Fails on the fault that record is of: basic time format with fractional seconds (hhmmss.sss)
*> without the decimal separator in the data.
*> ISO/IEC 1989:2023 §2023:15.3.3.2: "The decimal separator does not appear in the data associated with a basic common time
*> format with fractional seconds representation." §2023:15.3.3.6.1 NOTE 1 gives a basic value without it: "The value
*> "1014278124Z" interpreted according to the format 'hhmmss.ssssZ'" is 10:14:27.8124 UTC. §2023:15.41.4 rule 1: "The
*> returned value is a representation of the standard numeric time contained in argument-2 according to the format in
*> argument-1." §2023:15.79.4 rule 1 takes S as "the portion of argument-2 corresponding to the seconds subfield of
*> argument-1". §2023:15.92.4 rule 1: "If no format problems or range problems occur during the evaluation of argument-2
*> according to the format in argument-1, the value returned is zero." Expected output under the 2023 rules:
*> In the 2014 lineage (CD 1.2) the same sentence stands beside a normative Table 22 whose basic fractional example values
*> carry the separator, so a 2014 implementation that writes it follows part of its own standard; 2023 moved those examples
*> to an informative annex (where they still show the separator, without normative force).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4523FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-SECS PIC 9(5)V999 VALUE 45296.125.
01 WS-NUM  PIC 9(5)V999 VALUE 0.
01 WS-POS  PIC 99 VALUE 0.
PROCEDURE DIVISION.
    DISPLAY "FT  [" FUNCTION FORMATTED-TIME ("hhmmss.sss" WS-SECS) "]"
    DISPLAY "LEN " FUNCTION LENGTH
        (FUNCTION FORMATTED-TIME ("hhmmss.sss" WS-SECS))
    COMPUTE WS-NUM = FUNCTION SECONDS-FROM-FORMATTED-TIME
        ("hhmmss.sss" "123456125")
    DISPLAY "SFT " WS-NUM
    COMPUTE WS-POS = FUNCTION TEST-FORMATTED-DATETIME
        ("hhmmss.sss" "123456125")
    DISPLAY "TST " WS-POS
    STOP RUN.
