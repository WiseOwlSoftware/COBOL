*>--- conformance-case
*> id: destination_two_level_varying
*> rules: [GR-13.18.18.4-5, 2002-GR-13.16.17.3-5, 2014-GR-13.18.18.3-5]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*> portable: unverified
*>---
      *> 13.18.18.4 GR5: subscripts of VARYING clauses "may be used to store different occurrences of the data item in
      *> the same number of different occurrences of the destination item"; I runs 1, 2 and J runs 3, 2, 1. The input
      *> is 123 / 456. OX (I J): each row reversed, 321 654. OT (J I): 36 25 14. OS (1 2) has no VARYING subscript and
      *> is "unchanged": each of the six moves goes to that one item and the last (6) stays.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSTVAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 R OCCURS 2 VARYING I.
             10 C OCCURS 3 VARYING J FROM 3 BY -1 PIC 9
                DESTINATION OX (I J) OT (J I) OS (1 2).
       01 O1.
          05 OCCURS 2.
             10 OX PIC 9 OCCURS 3.
       01 O2.
          05 OCCURS 3.
             10 OT PIC 9 OCCURS 2.
       01 O3 VALUE "000000".
          05 OCCURS 2.
             10 OS PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
           MOVE "123456" TO REC
           VALIDATE REC
           DISPLAY O1
           DISPLAY O2
           DISPLAY O3
           STOP RUN.
