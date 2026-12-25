*>--- conformance-case
*> id: validate_default_and_destination_in_a_national_group
*> rules: [GR-14.9.50.4-1, 2014-GR-14.9.46.3-1, 2002-GR-14.8.46.3-1,
*>    2014-GR-13.18.40.3-14]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:14.9.50.4 GR1 (§2014:14.9.46.3 GR1, §2002:14.8.46.3 GR1): each
*> elementary item within a national group is checked for its format, and "Any
*> DEFAULT, DESTINATION, or VALUE clause specified, applies to the elementary
*> item or group item on which it is specified".
*> N-A holds 1X and is invalid on format, so its default 42 goes to its
*> destination. N-B holds spaces, so its default DB goes. N-C holds OK, which
*> is valid, and goes itself. The items of the group N-G hold spaces, so the
*> default of the group goes (§2023:13.18.17.4 GR1 c). A compiler that does not
*> apply DEFAULT in a national group moves 1X and spaces; one that takes the
*> group NREC for one item of class national finds nothing invalid.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALNDEF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 OUT-A PIC X(2) VALUE "..".
01 OUT-B PIC N(2) VALUE N"..".
01 OUT-C PIC N(2) VALUE N"..".
01 OUT-G PIC N(4) VALUE N"....".
01 NREC GROUP-USAGE NATIONAL.
   05 N-A PIC 9(2) DEFAULT 42 DESTINATION IS OUT-A.
   05 N-B PIC N(2) DEFAULT N"DB" DESTINATION IS OUT-B.
   05 N-C PIC N(2) DEFAULT N"DC" DESTINATION IS OUT-C.
   05 N-G DEFAULT N"GRPD" DESTINATION IS OUT-G.
      10 N-G1 PIC N(2).
      10 N-G2 PIC N(2).
PROCEDURE DIVISION.
M-1.
    MOVE N"1XOKOKABCD" TO NREC
    MOVE SPACES TO N-B
    MOVE SPACES TO N-G
    VALIDATE NREC
    DISPLAY "A " OUT-A
    IF OUT-B = N"DB" DISPLAY "B DB" ELSE DISPLAY "B OTHER" END-IF
    IF OUT-C = N"OK" DISPLAY "C OK" ELSE DISPLAY "C OTHER" END-IF
    IF OUT-G = N"GRPD" DISPLAY "G GRPD" ELSE DISPLAY "G OTHER"
    END-IF
    STOP RUN.
