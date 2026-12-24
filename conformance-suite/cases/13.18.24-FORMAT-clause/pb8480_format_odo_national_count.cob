*>--- conformance-case
*> id: pb8480_format_odo_national_count
*> rules: [GR-13.18.24.4-3, GR-13.18.24.4-9, GR-13.18.24.4-11,
*>    2014-GR-13.18.24.3-3, 2014-GR-13.18.24.3-9, 2014-GR-13.18.24.3-11,
*>    2002-GR-13.16.22.3-3, 2002-GR-13.16.22.3-9, 2002-GR-13.16.22.3-11]
*> accept: {from: 2002}
*> constructs: [format-clause-2002]
*> requires: [A.3-23, A.4.8]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: every RESTORED line rests on the implementor excluding none
*> of these items from restoration (2002 13.16.22.3 GR11).
*>
*> The FORMAT clause over a table whose DEPENDING ON data item is a signed
*> integer of USAGE NATIONAL with a leading separate sign. "Elementary data
*> description entries of the selected record description entry are used to
*> determine the data items to be formatted" (2002 13.16.22.3 GR3, 2014
*> 13.18.24.3 GR3, 2023 13.18.24.4 GR3), and the table has as many
*> occurrences as that item's value, however its usage is described. The
*> DEPENDING ON item of the RECORD clause receives the size of the record
*> read: 2 national characters (4 bytes here, so it is taken from FUNCTION
*> BYTE-LENGTH) and one character for each occurrence. Why it can fail: the
*> count read from the bytes of the national characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8480C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "PB8480C.DAT".
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS DEPENDING ON SZ
    FORMAT CHARACTER DATA.
01 R.
   05 N PIC S9 USAGE NATIONAL SIGN IS LEADING SEPARATE.
   05 T PIC S9 OCCURS 0 TO 5 DEPENDING ON N.
WORKING-STORAGE SECTION.
01 SZ PIC 99.
01 I PIC 9.
01 C PIC 9.
01 COUNTS VALUE "305".
   05 CN PIC 9 OCCURS 3.
01 BAD PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
       MOVE CN (C) TO N
       PERFORM VARYING I FROM 1 BY 1 UNTIL I > CN (C)
          COMPUTE T (I) = C - I
       END-PERFORM
       COMPUTE SZ = FUNCTION BYTE-LENGTH (N) + CN (C)
       WRITE R
    END-PERFORM
    CLOSE F
    OPEN INPUT F
    PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
       MOVE 5 TO N
       INITIALIZE R
       MOVE 0 TO SZ BAD
       READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ
       IF N NOT = CN (C) OR SZ NOT = FUNCTION BYTE-LENGTH (N) + CN (C)
          MOVE 1 TO BAD
       END-IF
       PERFORM VARYING I FROM 1 BY 1 UNTIL I > CN (C)
          IF T (I) NOT = C - I MOVE 1 TO BAD END-IF
       END-PERFORM
       IF BAD = 0 DISPLAY "RECORD " C " RESTORED"
       ELSE DISPLAY "RECORD " C " WRONG " N " " SZ END-IF
    END-PERFORM
    CLOSE F
    STOP RUN.
