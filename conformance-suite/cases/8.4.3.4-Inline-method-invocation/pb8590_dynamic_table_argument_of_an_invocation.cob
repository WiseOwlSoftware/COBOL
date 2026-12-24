*>--- conformance-case
*> id: pb8590_dynamic_table_argument_of_an_invocation
*> rules: [GR-8.4.3.4.4-1, 2014-GR-8.4.2.4.3-1]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*> portable: unverified
*>---
*> The arguments of an inline invocation "are the operands specified within parentheses in the inline method
*> invocation" (§2023:8.4.3.4.4 GR1a, §2014:8.4.2.4.3 GR1a). Here the operand is an element of a dynamic-capacity
*> table and the invocation is the subscript of a receiving operand (kb/Work PB8590).
*>
*> Expected values are DERIVED. DT holds 5 4 3 2 1 and N is 3, so DT(N) is 3 and PLUS1 returns 4.
*>   1  E(4) of 10 20 30 40 50 becomes 7.
*>   2  DT(4) = 2 becomes 2 + 4 = 6.
*>   3  the argument DT(N) + 0 is an expression of value 3: E(4) becomes 8.
IDENTIFICATION DIVISION.
CLASS-ID. PB8590DK INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. PLUS1.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(3).
01 R PIC 9(3).
PROCEDURE DIVISION USING P RETURNING R.
   COMPUTE R = P + 1.
END METHOD PLUS1.
END FACTORY.
END CLASS PB8590DK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB8590DP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS PB8590DK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DB.
   02 DT PIC 9(3) OCCURS DYNAMIC CAPACITY IN DC FROM 5.
01 EB.
   02 E PIC 9(3) OCCURS 5.
01 N PIC 9(3) VALUE 3.
01 J PIC 9(3).
PROCEDURE DIVISION.
MAIN.
   PERFORM VARYING J FROM 1 BY 1 UNTIL J > 5
      COMPUTE DT(J) = 6 - J
      COMPUTE E(J) = J * 10
   END-PERFORM
   MOVE 7 TO E(PB8590DK :: "PLUS1" (DT(N)))
   DISPLAY "1 " EB
   ADD PB8590DK :: "PLUS1" (DT(N)) TO DT(PB8590DK :: "PLUS1" (DT(N)))
   DISPLAY "2 " DT(4)
   MOVE 8 TO E(PB8590DK :: "PLUS1" (DT(N) + 0))
   DISPLAY "3 " EB
   STOP RUN.
END PROGRAM PB8590DP.
