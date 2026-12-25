*>--- conformance-case
*> id: test_numval_family_36_digits_standard_binary
*> rules: [RV-15.93.4-1, RV-15.94.4-1, RV-15.95.4-1, 2014-RV-15.86.3-1,
*>    2014-RV-15.87.3-1, 2014-RV-15.88.3-1]
*> accept: {from: 2014}
*> requires: [A.3-2]
*> source-format: free
*>---
*> Under standard-binary arithmetic the argument of NUMVAL and NUMVAL-C and
*> the significand of the argument of NUMVAL-F have at most 35 digits
*> (§2023:15.67.3 AR4, §2023:15.68.3 AR7, §2023:15.69.3 AR3): "If standard-
*> binary arithmetic is in effect, and the argument has more than 35 digits,
*> the returned value is the position of the 36th digit" (§2023:15.93.4 RV1 b)
*> 3), the same in §2023:15.94.4 and, of the significand, in §2023:15.95.4).
*> The currency sign moves the position by one. The phrase STANDARD-BINARY
*> is processor-dependent (§2023:A.3 item 2).
*> A compiler that keeps the limit of native arithmetic (31) gives 32 and 33
*> in every line, one that takes the limit of standard-decimal arithmetic
*> (34) gives 35 and 36, one without a limit 0.
IDENTIFICATION DIVISION.
PROGRAM-ID. TNV36BIN.
OPTIONS.
    ARITHMETIC IS STANDARD-BINARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D-MOST PIC X(35) VALUE
   "12345678901234567890123456789012345".
01 D-MORE PIC X(36) VALUE
   "123456789012345678901234567890123456".
01 C-MOST PIC X(36).
01 C-MORE PIC X(37).
01 F-MOST PIC X(38).
01 F-MORE PIC X(39).
01 P PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    STRING "$" D-MOST DELIMITED BY SIZE INTO C-MOST
    STRING "$" D-MORE DELIMITED BY SIZE INTO C-MORE
    STRING D-MOST "E-9" DELIMITED BY SIZE INTO F-MOST
    STRING D-MORE "E-9" DELIMITED BY SIZE INTO F-MORE
    MOVE FUNCTION TEST-NUMVAL(D-MOST) TO P
    DISPLAY "TEST-NUMVAL   " P
    MOVE FUNCTION TEST-NUMVAL(D-MORE) TO P
    DISPLAY "TEST-NUMVAL   " P
    MOVE FUNCTION TEST-NUMVAL-C(C-MOST) TO P
    DISPLAY "TEST-NUMVAL-C " P
    MOVE FUNCTION TEST-NUMVAL-C(C-MORE) TO P
    DISPLAY "TEST-NUMVAL-C " P
    MOVE FUNCTION TEST-NUMVAL-F(F-MOST) TO P
    DISPLAY "TEST-NUMVAL-F " P
    MOVE FUNCTION TEST-NUMVAL-F(F-MORE) TO P
    DISPLAY "TEST-NUMVAL-F " P
    STOP RUN.
