*>--- conformance-case
*> id: pb8040_call_overflow
*> rules: [GR-8.5.1.9.6-1, 2014-GR-8.5.1.6.3.6-1, SR-14.9.4.3-5, SR-14.9.4.3-9, 2014-SR-14.9.4.2-5, 2014-SR-14.9.4.2-9]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.4, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> Fails if the exception condition is not raised once for each reference above the capacity.
      *> kb/Work PB8040. "EC-BOUND-OVERFLOW exception condition shall exist when a dynamic-capacity table has an expected capacity
      *> and an operation causes this expected capacity to be exceeded" (2023:8.5.1.9.6 1); 2014:8.5.1.6.3.6 1)). The operation
      *> is the CALL, whose BY REFERENCE and RETURNING identifiers are receiving operands (14.9.4 SR5 and SR9), so the checking
      *> in effect for the CALL decides, not that of the called program. After RESUME with NEXT STATEMENT "the operation shall
      *> be allowed to continue": the called program runs and its value arrives.
      *>  1  BY REFERENCE.  2  RETURNING.  3  RETURNING with the NESTED phrase.
      *>  4  two arguments: the second finds the expected capacity already exceeded, "no exception shall exist", so DECL is
      *>     displayed once. A USE procedure ran for a condition of the CALL, so of its NOT ON EXCEPTION phrase "the
      *>     imperative-statement in that phrase is not executed" (2023:14.6.13.1.4 3); 2014:14.6.12.1.3 2)).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8040CO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 U. 02 N PIC 9(3) OCCURS DYNAMIC CAPACITY IN UC TO 2.
01 L PIC 99.
PROCEDURE DIVISION.
DECLARATIVES.
DS SECTION. USE AFTER EXCEPTION CONDITION EC-BOUND-OVERFLOW.
DP. DISPLAY "DECL". RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MS SECTION.
MP.
>>TURN EC-BOUND-OVERFLOW CHECKING ON
 CALL "PB8040GRS" USING BY REFERENCE N (3)
 MOVE UC TO L DISPLAY "1 " L (1:) " " N (3) (1:)
 SET UC TO 0
 CALL "PB8040GRR" RETURNING N (3)
 MOVE UC TO L DISPLAY "2 " L (1:) " " N (3) (1:)
 SET UC TO 0
 CALL "PB8040GRR" AS NESTED RETURNING N (3)
 MOVE UC TO L DISPLAY "3 " L (1:) " " N (3) (1:)
 SET UC TO 0
 CALL "PB8040GRS" USING BY REFERENCE N (3) N (4)
   ON EXCEPTION DISPLAY "ONEX" NOT ON EXCEPTION DISPLAY "NOTONEX" END-CALL
 MOVE UC TO L DISPLAY "4 " L (1:) " " N (3) (1:)
>>TURN EC-BOUND-OVERFLOW CHECKING OFF
 STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8040GRS.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(3).
01 Q PIC 9(3).
PROCEDURE DIVISION USING P Q.
 MOVE 5 TO P GOBACK.
END PROGRAM PB8040GRS.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8040GRR.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(3).
PROCEDURE DIVISION RETURNING P.
 MOVE 8 TO P GOBACK.
END PROGRAM PB8040GRR.
END PROGRAM PB8040CO.
