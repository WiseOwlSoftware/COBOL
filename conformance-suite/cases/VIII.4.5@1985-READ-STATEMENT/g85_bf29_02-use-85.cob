      *>--- conformance-case
      *> id: g85_bf29_02-use-85
      *> rules: [1985-GR-VIII.4.5.4-13, 1985-GR-VIII.4.5.4-4,
      *>    2014-GR-14.9.29.3-17]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of the RX legs of g85_bf29_02, with DK wide enough (PIC 99) for every record number, so
      *> the branch of GR10 that depends on the key item's size (N4 of the original) is not used. The READ NEXT of a dynamic file
      *> retrieves the next logical record (§1985:VIII.4.5.4 GR13); the file position indicator set by OPEN and START selects the
      *> first record whose number is not less than it, one set by a READ the first greater (GR4 c, d); the READ that finds no
      *> next record is at end 10; the READ after it finds no valid next record (GR4a, GR12): 46, the one critical status of the
      *> run, shown by the USE procedure of RX, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows
      *> it to the implementor).
      *
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B2902U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RW ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WK
               FILE STATUS IS FS-W.
           SELECT RX ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS DK
               FILE STATUS IS FS-D.
           SELECT RE ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS EK
               FILE STATUS IS FS-E.
           SELECT OPTIONAL RO ASSIGN TO "g85bf2902n.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS OK
               FILE STATUS IS FS-O.
       DATA DIVISION.
       FILE SECTION.
       FD  RW.
       01  WREC PIC X(5).
       FD  RX.
       01  DREC PIC X(5).
       FD  RE.
       01  EREC PIC X(5).
       FD  RO.
       01  OREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WK   PIC 99.
       01  DK   PIC 99.
       01  EK   PIC 99.
       01  OK   PIC 99.
       01  FS-W PIC XX.
       01  FS-D PIC XX.
       01  FS-E PIC XX.
       01  FS-O PIC XX.
       01  DK-E PIC Z9.
       01  EK-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RX-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RX.
       RX-ERR-PARA.
           DISPLAY "USE RX " FS-D.
           STOP RUN.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN OUTPUT RW.
           MOVE 2 TO WK.
           MOVE "REC02" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W2 INVALID " FS-W.
           MOVE 5 TO WK.
           MOVE "REC05" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W5 INVALID " FS-W.
           MOVE 7 TO WK.
           MOVE "REC07" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W7 INVALID " FS-W.
           MOVE 12 TO WK.
           MOVE "REC12" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W12 INVALID " FS-W.
           CLOSE RW.
           OPEN INPUT RX.
           MOVE 2 TO DK.
           READ RX INVALID KEY
           DISPLAY "R1 INVALID " FS-D
               NOT INVALID KEY
               DISPLAY "R1 " DREC " " FS-D.
           READ RX NEXT AT END
           DISPLAY "N6 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N6 " DREC " " FS-D " " DK-E.
           CLOSE RX.
           OPEN INPUT RX.
           READ RX NEXT AT END
           DISPLAY "N1 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N1 " DREC " " FS-D " " DK-E.
           MOVE 5 TO DK.
           START RX KEY IS EQUAL TO DK
               INVALID KEY
               DISPLAY "ST INVALID " FS-D.
           READ RX NEXT AT END
           DISPLAY "N2 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N2 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N3 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N3 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N4 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N4 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N5 AT END " FS-D.
           READ RX NEXT AT END
           DISPLAY "N7 AT END " FS-D.
           DISPLAY "NOT REACHED".
           STOP RUN.
