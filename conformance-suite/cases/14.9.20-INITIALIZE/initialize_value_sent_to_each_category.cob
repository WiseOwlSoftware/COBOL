      *>--- conformance-case
      *> id: initialize_value_sent_to_each_category
      *> rules: [GR-14.9.20.4-6, GR-14.9.20.4-5, SR-14.9.20.3-1,
      *>    GR-14.9.20.4-2, 2014-GR-14.9.19.3-2, 2002-GR-14.8.19.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.4 GR6: the value that each item receives. P, R
      *> and O are a pointer, a program-pointer and an object reference
      *> that refer to something. ALL TO VALUE sends them NULL (GR6 a1,
      *> a2), and so does a plain INITIALIZE (GR6 c).
      *> The table T gets the value of each occurrence, a and b (GR6
      *> a3).
      *> The items of G hold no spaces and no zeros. A plain INITIALIZE
      *> sends spaces to the alphabetic, alphanumeric,
      *> alphanumeric-edited, national and national-edited items and
      *> zeros to the boolean, numeric and numeric-edited items (GR6 c,
      *> the table).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INISEND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X  PIC X.
       01  P  USAGE POINTER.
       01  R  USAGE PROGRAM-POINTER.
       01  O  USAGE OBJECT REFERENCE BASE.
       01  TT.
           05 T PIC X OCCURS 2 TIMES
              VALUES ARE "a" "b" FROM (1) TO (2).
       01  G.
           05 GA PIC A(2).
           05 GX PIC X(2).
           05 GY PIC X/X.
           05 GN PIC N(2).
           05 GM PIC N/N.
           05 GB PIC 1(2).
           05 G9 PIC 9(2).
           05 GZ PIC 9.9.
       01  WB PIC X(2).
       01  W9 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM REFER-TO-SOMETHING
           PERFORM SHOW-THEM
           INITIALIZE P R O ALL TO VALUE
           PERFORM SHOW-THEM
           PERFORM REFER-TO-SOMETHING
           INITIALIZE P R O
           PERFORM SHOW-THEM
           MOVE "xy" TO TT
           INITIALIZE TT ALL TO VALUE
           DISPLAY TT
           MOVE "AB" TO GA
           MOVE "CD" TO GX
           MOVE "EF" TO GY
           MOVE N"GH" TO GN
           MOVE N"IJ" TO GM
           MOVE B"11" TO GB
           MOVE 34 TO G9
           MOVE 5.6 TO GZ
           PERFORM SHOW-GROUP
           INITIALIZE G
           PERFORM SHOW-GROUP
           STOP RUN.
       REFER-TO-SOMETHING.
           SET P TO ADDRESS OF X
           SET R TO ADDRESS OF PROGRAM "INISEND"
           INVOKE BASE "NEW" RETURNING O.
       SHOW-THEM.
           IF P = NULL
               DISPLAY "P NULL " WITH NO ADVANCING
           ELSE
               DISPLAY "P SET " WITH NO ADVANCING
           END-IF
           IF R = NULL
               DISPLAY "R NULL " WITH NO ADVANCING
           ELSE
               DISPLAY "R SET " WITH NO ADVANCING
           END-IF
           IF O = NULL
               DISPLAY "O NULL"
           ELSE
               DISPLAY "O SET"
           END-IF.
       SHOW-GROUP.
           MOVE GB TO WB
           MOVE G9 TO W9
           DISPLAY GA "|" GX "|" GY "|" WB "|" W9 "|" GZ "|"
           IF GN = N"  "
               DISPLAY "GN SPACES " WITH NO ADVANCING
           ELSE
               DISPLAY "GN OTHER " WITH NO ADVANCING
           END-IF
           IF GM = N" / "
               DISPLAY "GM SPACES"
           ELSE
               DISPLAY "GM OTHER"
           END-IF.
