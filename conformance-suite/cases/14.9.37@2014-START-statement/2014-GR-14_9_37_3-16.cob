      *>--- conformance-case
      *> id: 2014-GR-14_9_37_3-16
      *> rules: [2014-GR-14.9.37.3-16]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.37.3 GR16 (START statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S063GR16.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "k16.dat" ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC RECORD KEY IS PK
           ALTERNATE RECORD KEY IS AK
           FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD IX.
       01 X-REC.
          05 PK.
             10 PK-HEAD PIC X.
             10 PK-TAIL PIC X.
          05 AK.
             10 AK-HEAD PIC XX.
             10 AK-TAIL PIC XX.
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IX
           MOVE "01BBK1" TO X-REC
           WRITE X-REC
           MOVE "02AAK9" TO X-REC
           WRITE X-REC
           MOVE "03BBK2" TO X-REC
           WRITE X-REC
           CLOSE IX
           OPEN INPUT IX
           MOVE "BB" TO AK-HEAD
           START IX KEY = AK-HEAD
           INVALID KEY DISPLAY "A INVALID"
           END-START
           READ IX NEXT AT END DISPLAY "A END" END-READ
           DISPLAY "A1 " X-REC
           READ IX NEXT AT END DISPLAY "A END" END-READ
           DISPLAY "A2 " X-REC
           MOVE "0" TO PK-HEAD
           START IX KEY = PK-HEAD
           INVALID KEY DISPLAY "B INVALID"
           END-START
           READ IX NEXT AT END DISPLAY "B END" END-READ
           DISPLAY "B1 " X-REC
           READ IX NEXT AT END DISPLAY "B END" END-READ
           DISPLAY "B2 " X-REC
           CLOSE IX
           STOP RUN.
