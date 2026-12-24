*>--- conformance-case
*> id: pb8091_accept_dynamic_length
*> rules: [GR-14.9.1.4-3, GR-14.9.1.4-4, DOC-A.1-5, 2014-GR-14.9.1.3-3,
*>    2014-GR-14.9.1.3-4, 2014-DOC-A.1-5]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*> portable: unverified
*> stdin: pb8091_accept_dynamic_length.in
*>---
*> NOT PORTABLE: the size of a transfer is the implementor's (§2023:14.9.1.4 GR2); WiseOwl COBOL's is one line of
*> input padded with spaces to a whole number of 80-character records (docs/conformance/7/DOC-A.1-5.md).
*> A dynamic-length receiver takes the transfer as its content: "the new value becomes the content of the item.
*> The new length of the dynamic-length elementary item is determined by the length of new content"
*> (§2023:8.5.1.10.4, §2014:8.5.1.7.3). So one ACCEPT is one transfer, with LIMIT or without:
*>   D (no LIMIT), then "HELLO THERE":   80
*>   D again, a line of 105 characters:  160, its last character of data at 105
*>   L (LIMIT 100), "second":            80, and no second line is requested (§2023:14.9.1.4 GR4a has nothing to fill)
*>   L, a line of 105 characters:        100: "If the maximum length is reached, the value is truncated on the right"
*>   N (national), "nat":                80 national characters, 160 bytes: FUNCTION LENGTH returns "the current length
*>                                       of argument-1 in bytes" (§2023:15.50.4 RV6, §2014:15.46.3 RV6)
*>   X, a fixed item, "after":           the line after N's, so no ACCEPT above took more than its own
*>   D at the end of the input:          0: nothing is transferred, and a new content of length zero gives length zero
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8091A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC X DYNAMIC LENGTH.
01 L PIC X DYNAMIC LENGTH LIMIT IS 100.
01 N PIC N DYNAMIC LENGTH.
01 X PIC X(8).
01 C PIC 9(5).
PROCEDURE DIVISION.
MAIN-P.
    ACCEPT D
    COMPUTE C = FUNCTION LENGTH(D)
    DISPLAY "D1 " C " [" D(1:11) "]"
    ACCEPT D
    COMPUTE C = FUNCTION LENGTH(D)
    DISPLAY "D2 " C " [" D(101:6) "]"
    ACCEPT L
    COMPUTE C = FUNCTION LENGTH(L)
    DISPLAY "L1 " C " [" L(1:8) "]"
    ACCEPT L
    COMPUTE C = FUNCTION LENGTH(L)
    DISPLAY "L2 " C " [" L(96:5) "]"
    ACCEPT N
    COMPUTE C = FUNCTION LENGTH(N)
    DISPLAY "N  " C " [" FUNCTION DISPLAY-OF(N(1:4)) "]"
    ACCEPT X
    DISPLAY "X  [" X "]"
    ACCEPT D
    COMPUTE C = FUNCTION LENGTH(D)
    DISPLAY "D3 " C
    STOP RUN.
END PROGRAM PB8091A.
