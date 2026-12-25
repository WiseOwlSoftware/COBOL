*>--- conformance-case
*> id: variable_length_group_argument_of_length_functions
*> rules: [AR-15.3-p3, RV-15.50.4-7]
*> accept: {from: 2023}
*> requires: [A.4.4, A.4.5]
*> source-format: free
*>---
*> §2023:15.3: "A variable-length group shall be referenced as an
*> argument to a function only when explicitly permitted in the
*> function definition." LENGTH and BYTE-LENGTH permit it
*> (§2023:15.50.4 RV7, §2023:15.14.4 RV6): the value is the sum of the
*> lengths of the other items, the current lengths of the dynamic-
*> length items and the lengths of the dynamic-capacity tables at their
*> current capacity. VG is 3 characters, "hello" and then "hi", and a
*> table of 2 characters by 1 and then 3 entries: 3 + 5 + 2 = 10, 3 + 2
*> + 2 = 7, and 3 + 2 + 6 = 11. The bytes are those of an alphanumeric
*> item of the same length.
*> Fails if the argument is refused, or if the greatest or an initial
*> length is given.
IDENTIFICATION DIVISION.
PROGRAM-ID. VLGARG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 VG.
  05 VF PIC X(3).
  05 VD PIC X DYNAMIC LENGTH LIMIT IS 20.
  05 VT PIC X(2) OCCURS DYNAMIC CAPACITY IN VC FROM 1 TO 5.
01 X10 PIC X(10).
01 X11 PIC X(11).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "abc" TO VF
    MOVE "hello" TO VD
    MOVE "11" TO VT(1)
    MOVE FUNCTION LENGTH(VG) TO E DISPLAY "LENGTH " E
    IF FUNCTION BYTE-LENGTH(VG) = FUNCTION BYTE-LENGTH(X10)
        DISPLAY "BYTES OK" ELSE DISPLAY "BYTES WRONG" END-IF
    MOVE "hi" TO VD
    MOVE FUNCTION LENGTH(VG) TO E DISPLAY "LENGTH " E
    MOVE "33" TO VT(3)
    MOVE FUNCTION LENGTH(VG) TO E DISPLAY "LENGTH " E
    IF FUNCTION BYTE-LENGTH(VG) = FUNCTION BYTE-LENGTH(X11)
        DISPLAY "BYTES OK" ELSE DISPLAY "BYTES WRONG" END-IF
    STOP RUN.
