      *>--- conformance-case
      *> id: 2014-GR-14_9_37_3-15
      *> rules: [2014-GR-14.9.37.3-15]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.37.3 GR15 (START statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S063G15.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s063g15.dat" ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC RECORD KEY IS P
           ALTERNATE RECORD KEY IS A WITH DUPLICATES
           FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 P PIC XX.
          05 A PIC XX.
          05 D PIC X.
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "A1ZZ1" TO R WRITE R
           MOVE "B1YY2" TO R WRITE R
           MOVE "B2XX3" TO R WRITE R
           MOVE "C1YY4" TO R WRITE R
           CLOSE F
           OPEN INPUT F
           MOVE "YY" TO A
           START F KEY IS EQUAL TO A
               INVALID KEY DISPLAY "ALT INVALID"
           END-START
           READ F NEXT RECORD AT END DISPLAY "END" END-READ
           DISPLAY "ALT " ST " " R
           MOVE "B1" TO P
           MOVE "ZZ" TO A
           START F
               INVALID KEY DISPLAY "PRIME INVALID"
               NOT INVALID KEY DISPLAY "PRIME FOUND"
           END-START
           READ F NEXT RECORD AT END DISPLAY "END" END-READ
           DISPLAY "N1 " R
           READ F NEXT RECORD AT END DISPLAY "END" END-READ
           DISPLAY "N2 " R
           MOVE "B9" TO P
           MOVE "YY" TO A
           START F KEY IS EQUAL TO A
               INVALID KEY DISPLAY "ALT INVALID"
           END-START
           MOVE "B9" TO P
           START F
               INVALID KEY DISPLAY "PRIME INVALID " ST
               NOT INVALID KEY DISPLAY "PRIME FOUND"
           END-START
           CLOSE F
           STOP RUN.
