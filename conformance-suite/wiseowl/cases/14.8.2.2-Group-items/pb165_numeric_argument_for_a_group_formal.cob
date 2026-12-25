*>--- conformance-case
*> id: pb165_numeric_argument_for_a_group_formal
*> rules: [2002-SR-14.7.1.1-1, 2014-SR-14.8.1.1-1, SR-14.8.2.2-1]
*> accept: {from: 2002}
*> requires: [A.3-46]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB165. §2023:14.8.2.2 SR1 (§2014:14.8.1.1, §2002:14.7.1.1): for an argument passed by reference "that argument or the formal
*> parameter corresponding to that argument shall be an alphanumeric group item or an elementary item of category
*> alphanumeric". The rule applies only where one of the two is an alphanumeric group, so as printed it is always satisfied; WiseOwl
*> reads it as a rule on the OTHER of the two, and a numeric argument for a
*> group of the same length sets EC-PROGRAM-ARG-MISMATCH. The clause does not decide it for another compiler, so this is our
*> own test. Fails if the numeric argument is taken.
>>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB165NGM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N8 PIC 9(8) VALUE 12345678.
PROCEDURE DIVISION.
MAIN-P.
    CALL "PB165NGS" USING BY REFERENCE N8
        ON EXCEPTION DISPLAY "N8->G8 REF EXC"
        NOT ON EXCEPTION DISPLAY "N8->G8 REF OK"
    END-CALL
    STOP RUN.
END PROGRAM PB165NGM.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB165NGS.
DATA DIVISION.
LINKAGE SECTION.
01 L.
   05 LA PIC X(4).
   05 LB PIC X(4).
PROCEDURE DIVISION USING L.
P1.
    GOBACK.
END PROGRAM PB165NGS.
