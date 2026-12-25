*>--- conformance-case
*> id: 2002-GR-11_8_4_2-1
*> rules: [2002-GR-11.8.4.2-1, 2002-GR-11.8.4.2-3, 2014-GR-11.9.4.2-1, GR-11.9.5.2-1, 2014-GR-11.9.4.2-5,
*>    GR-11.9.5.2-4, 2014-GR-8.8.1.2-p1, 2002-GR-8.8.1.2-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:11.8.4.2 GR1: "If the NATIVE phrase is specified, the techniques used in handling arithmetic expressions and
*> intrinsic functions shall be those specified by the implementor, and the techniques used in handling arithmetic
*> statements and the SUM clause shall be those specified for native arithmetic in 8.8.1.2, Native arithmetic." The
*> techniques themselves are the implementor's, so no digit of an inexact result is an expected value. §2002:11.8.4.2
*> GR3: "If the ARITHMETIC clause is not specified in this source element or a containing source element, it is as if
*> the ARITHMETIC clause were specified with the NATIVE phrase." So a source element with ARITHMETIC IS NATIVE and one
*> without the clause use the same techniques. Two subprograms that differ only in that clause compute the same five
*> inexact values, and the caller compares them.
*> A compiler whose arithmetic without the clause is another one than its NATIVE arithmetic (standard arithmetic, for
*> example) displays DIFFERENT and the two values, where the two methods disagree in the twelve decimals kept.
*> The later texts have the same rule: §2014:11.9.4.2 GR1, §2023:11.9.5.2 GR1, §2014:11.9.4.2 GR5, §2023:11.9.5.2 GR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARMAIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A-RES.
   05 A-R PIC -(6)9.9(12) OCCURS 5 TIMES.
01 B-RES.
   05 B-R PIC -(6)9.9(12) OCCURS 5 TIMES.
01 I PIC 9.
PROCEDURE DIVISION.
    CALL "ARNONE" USING A-RES
    CALL "ARNATV" USING B-RES
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
        IF A-R (I) = B-R (I)
            DISPLAY "SAME"
        ELSE
            DISPLAY "DIFFERENT " A-R (I) " " B-R (I)
        END-IF
    END-PERFORM
    STOP RUN.
END PROGRAM ARMAIN.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARNONE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC 9(4) VALUE 3.
01 S PIC S9(6)V9(12).
LINKAGE SECTION.
01 RES.
   05 R PIC -(6)9.9(12) OCCURS 5 TIMES.
PROCEDURE DIVISION USING RES.
    COMPUTE S = 1 / T * 3
    MOVE S TO R (1)
    COMPUTE S = 2 / T / T * 9
    MOVE S TO R (2)
    COMPUTE S = (2 ** 0.5) ** 2
    MOVE S TO R (3)
    COMPUTE S = 100000 * (1 / 7) * (1 / 11)
    MOVE S TO R (4)
    DIVIDE 2 BY T GIVING S ROUNDED
    MOVE S TO R (5)
    GOBACK.
END PROGRAM ARNONE.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARNATV.
OPTIONS.
    ARITHMETIC IS NATIVE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC 9(4) VALUE 3.
01 S PIC S9(6)V9(12).
LINKAGE SECTION.
01 RES.
   05 R PIC -(6)9.9(12) OCCURS 5 TIMES.
PROCEDURE DIVISION USING RES.
    COMPUTE S = 1 / T * 3
    MOVE S TO R (1)
    COMPUTE S = 2 / T / T * 9
    MOVE S TO R (2)
    COMPUTE S = (2 ** 0.5) ** 2
    MOVE S TO R (3)
    COMPUTE S = 100000 * (1 / 7) * (1 / 11)
    MOVE S TO R (4)
    DIVIDE 2 BY T GIVING S ROUNDED
    MOVE S TO R (5)
    GOBACK.
END PROGRAM ARNATV.
