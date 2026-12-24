*>--- conformance-case
*> id: gr_8_5_1_9_6_1_implicit_overflow
*> rules: [GR-8.5.1.9.6-1, 2014-GR-8.5.1.6.3.6-1, GR-8.5.1.9.3-p1, 2014-GR-8.5.1.6.3.2-p1]
*> accept: {from: 2014}
*> requires: [A.4.4, A.4.12]
*> source-format: free
*> portable: unverified
*>---
      *> 2023:8.5.1.9.6 1) (2014:8.5.1.6.3.6 1)): EC-BOUND-OVERFLOW exists when an operation takes the table past its expected
      *> capacity; "If the change in capacity was implicit and the expected capacity had already been exceeded before the
      *> operation, no exception shall exist"; after RESUME with NEXT STATEMENT the operation continues.
      *>  1 to 3  MOVE within the capacity, across it, and past it when it is exceeded already.
      *>  4, 5    ADD GIVING and COMPUTE.    6, 7  a group MOVE that recreates the table (14.6.9.2).
      *>  8       UNSTRING: the second receiver crosses, the third finds it exceeded.
      *>  9 to 11 STRING, ACCEPT and INITIALIZE.    12  MOVE to three elements: one crossing.
>>TURN EC-BOUND-OVERFLOW CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8040IO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T. 02 E PIC 9(3) OCCURS DYNAMIC CAPACITY IN C FROM 1 TO 3 INITIALIZED.
01 S. 02 F PIC 9(3) OCCURS DYNAMIC CAPACITY IN SC.
01 D. 02 G PIC 9(3) OCCURS 5 VALUE 9.
01 N PIC 99 VALUE 0.
01 X PIC X(9) VALUE "ab,cd,ef".
01 U. 02 V PIC X(3) OCCURS DYNAMIC CAPACITY IN UC TO 1.
01 C9 PIC 9(3).
PROCEDURE DIVISION.
DECLARATIVES.
DS SECTION. USE AFTER EXCEPTION CONDITION EC-BOUND-OVERFLOW.
DP. ADD 1 TO N. DISPLAY "D" N " " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS). RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
MP.
 MOVE 1 TO E (3) MOVE C TO C9 DISPLAY "1 " C9
 MOVE 1 TO E (4) MOVE C TO C9 DISPLAY "2 " C9 " " E (4)
 MOVE 1 TO E (5) MOVE C TO C9 DISPLAY "3 " C9
 SET C TO 2 ADD 7 0 GIVING E (5) MOVE C TO C9 DISPLAY "4 " C9 " " E (5)
 SET C TO 1 COMPUTE E (6) = 4 + 4 MOVE C TO C9 DISPLAY "5 " C9 " " E (6)
 SET C TO 1 MOVE 5 TO F (5) MOVE S TO T MOVE C TO C9 DISPLAY "6 " C9 " " E (5)
 SET C TO 1 MOVE D TO T MOVE C TO C9 DISPLAY "7 " C9 " " E (5)
 UNSTRING X DELIMITED BY "," INTO V (1) V (2) V (3) MOVE UC TO C9 DISPLAY "8 " C9 " " V (1) V (2) V (3) "|"
 SET UC TO 0 STRING "zz" DELIMITED BY SIZE INTO V (2) MOVE UC TO C9 DISPLAY "9 " C9
 SET UC TO 0 ACCEPT V (2) FROM DATE MOVE UC TO C9 DISPLAY "10 " C9
 SET UC TO 0 INITIALIZE V (2) MOVE UC TO C9 DISPLAY "11 " C9 " " V (2) "|"
 SET UC TO 0 MOVE "q" TO V (1) V (2) V (3) MOVE UC TO C9 DISPLAY "12 " C9 " " V (3)
 STOP RUN.
