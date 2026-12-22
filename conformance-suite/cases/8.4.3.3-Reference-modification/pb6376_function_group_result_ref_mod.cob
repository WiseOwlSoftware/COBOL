*>--- conformance-case
*> id: pb6376_function_group_result_ref_mod
*> rules: [SR-8.4.3.3.3-2, GR-8.4.3.2.4-1, GR-8.4.3.3.4-5,
*>    2014-SR-8.4.2.3.2-2, 2014-SR-13.7.2-4]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6376. ISO 8.4.3.3.3 SR2: "If identifier-1 is a function-identifier, it shall reference an
      *> alphanumeric, boolean, or national function." 8.4.3.2.4 GR1: a user-defined function's temporary takes
      *> "the description, class, and category" of its RETURNING item, and 8.5.2.1: "an alphanumeric group item has
      *> class and category alphanumeric" (cite.py OK). So FUNCTION GRPA, whose RETURNING item is an alphanumeric
      *> group, is an alphanumeric function, and GRPN, whose RETURNING item is a national group (13.18.29 GR2, an
      *> elementary national item of its national positions), a national one: both results are reference-modified.
      *> 8.4.3.3.4 GR5a counts the positions of the item: GRPA () (2:3) is positions 2-4 of "ABCDEF", "BCD";
      *> GRPN () (3:3) is national positions 3-5, "CDE".
      *> Fails if the result's category is read from an elementary PICTURE (a group has none, so SR2 refused it,
      *> COBOL1629), or if the group is sliced other than through its own positions.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. GRPA6376.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R.
          05 R1 PIC X(3).
          05 R2 PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "ABC" TO R1
           MOVE "DEF" TO R2
           GOBACK.
       END FUNCTION GRPA6376.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. GRPN6376.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R GROUP-USAGE NATIONAL.
          05 R1 PIC N(3).
          05 R2 PIC N(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE N"ABC" TO R1
           MOVE N"DEF" TO R2
           GOBACK.
       END FUNCTION GRPN6376.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6376M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION GRPA6376
           FUNCTION GRPN6376.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3).
       01 N PIC N(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION GRPA6376 () (2:3) TO X
           DISPLAY X
           MOVE FUNCTION GRPN6376 () (3:3) TO N
           DISPLAY N
           STOP RUN.
       END PROGRAM PB6376M.
