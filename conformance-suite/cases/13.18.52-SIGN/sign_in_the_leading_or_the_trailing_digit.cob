*>--- conformance-case
*> id: sign_in_the_leading_or_the_trailing_digit
*> rules: [2002-GR-13.16.50.3-5, 2014-GR-13.18.52.3-5, GR-13.18.52.4-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.52.4 GR5 a): "The operational sign is presumed to be
*> associated with the leading (or, respectively, trailing) digit position
*> of the data item to which it applies." The rule is §2014:13.18.52.3 GR5
*> and §2002:13.16.50.3 GR5.
*> The item without a separate sign has a character for each digit, and the
*> sign is in the first (LEADING) or the last (TRAILING). How that
*> character shows the sign is the implementor's (GR5 b), so the test looks
*> at the other one, which has no sign: the digit 2 of -12 in the leading
*> form, the digit 1 in the trailing form. A compiler that puts the sign at
*> the other end has a sign in one of them.
IDENTIFICATION DIVISION.
PROGRAM-ID. SIGNPOS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  L PIC S9(2) SIGN IS LEADING.
01  T PIC S9(2) SIGN IS TRAILING.
PROCEDURE DIVISION.
MAIN-P.
    MOVE -12 TO L T
    IF L (2:1) = "2" DISPLAY "LEADING: SECOND HAS NO SIGN" ELSE DISPLAY "LEADING: SECOND HAS A SIGN" END-IF
    IF T (1:1) = "1" DISPLAY "TRAILING: FIRST HAS NO SIGN" ELSE DISPLAY "TRAILING: FIRST HAS A SIGN" END-IF
    IF L = T DISPLAY "SAME VALUE" ELSE DISPLAY "OTHER VALUE" END-IF
    STOP RUN.
