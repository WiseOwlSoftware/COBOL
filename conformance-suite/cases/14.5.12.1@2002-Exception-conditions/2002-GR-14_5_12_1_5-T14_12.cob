*>--- conformance-case
*> id: 2002-GR-14_5_12_1_5-T14_12
*> rules: [2002-GR-14.5.12.1.5-T14.12, 2014-GR-14.6.12.1.5-T14.15, GR-14.6.13.1.6-T13.19]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.12.1.5 Table 14 row 12: "EC-DATA-CONVERSION | NF | Conversion failed because of incomplete character
*> correspondence". Which national characters have no alphanumeric counterpart is the implementor's (§2002:15.21.3 RV1),
*> and the program finds it out for one of them, the highest of the national sequence. §2002:15.21.3 RV2: "If argument-2
*> is specified, the alphanumeric substitution character is returned for each national character in argument-1 that has
*> no corresponding alphanumeric character representation". So two references with the substitution characters 1 and 2
*> return different characters exactly when there is no counterpart. The third reference has no argument-2.
*> §2002:15.21.3 RV3: "If argument-2 is unspecified and argument-1 contains a national character for which there is no
*> corresponding alphanumeric character representation, an implementor-defined substitution character is used as the
*> corresponding alphanumeric character and the EC-DATA-CONVERSION exception condition is set to exist".
*> A compiler that never sets the condition displays NOT RAISED where there is no counterpart, one that sets it for a
*> character that was converted displays RAISED WITH A COUNTERPART, and one that takes the condition as fatal does not
*> display EXECUTION CONTINUES.
*> The later texts have the same rule: §2014:14.6.12.1.5 Table 14 row 15, §2023:14.6.13.1.6 Table 13 row 19.
>>TURN EC-DATA-CONVERSION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. DISPOFX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC N.
01 A PIC X.
01 B PIC X.
01 C PIC X.
01 E PIC X(30).
PROCEDURE DIVISION.
MAIN-P.
    MOVE HIGH-VALUES TO N
    MOVE FUNCTION DISPLAY-OF (N "1") TO A
    MOVE FUNCTION DISPLAY-OF (N "2") TO B
    SET LAST EXCEPTION TO OFF
    MOVE FUNCTION DISPLAY-OF (N) TO C
    MOVE FUNCTION EXCEPTION-STATUS TO E
    DISPLAY "EXECUTION CONTINUES"
    IF A = B
        IF E = SPACES DISPLAY "CONSISTENT" ELSE DISPLAY "RAISED WITH A COUNTERPART" END-IF
    ELSE
        IF E = "EC-DATA-CONVERSION" DISPLAY "CONSISTENT" ELSE DISPLAY "NOT RAISED" END-IF
    END-IF
    STOP RUN.
