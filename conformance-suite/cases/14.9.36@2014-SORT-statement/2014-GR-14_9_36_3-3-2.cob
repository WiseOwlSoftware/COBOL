      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-3-2
      *> rules: [2014-GR-14.9.36.3-3, 2002-GR-14.8.36.3-3,
      *>    GR-14.9.40.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR3 (§2002:14.8.36.3 GR3, §2023:14.9.40.4 GR3):
      *> with DUPLICATES the order of records or elements whose keys are
      *> equal is a) "The order of the associated input files as
      *> specified in the SORT statement", and in a file that in which
      *> the records are read; b) "The order in which these records are
      *> released by an input procedure"; c) "The relative order of the
      *> contents of these table elements before sorting takes place."
      *> FILE: two files of 9000 records with three keys. The statement
      *> names U2 first, the FILE-CONTROL paragraph U1. Within a key the
      *> records of U2 come first, and in each file SN rises.
      *> RELEASED: 200 records with two keys; SN falls from 200 to 1 as
      *> they are released, so it falls within each key.
      *> TABLE: 200 elements with two keys; WN rises within each key.
      *> BAD counts the neighbours in another order.
      *> Fails if a sort keeps the order of equal keys in short runs
      *> only, takes the files in the order of their entries, or orders
      *> equal keys by the rest of the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR3BIG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "GR3BIGW.TMP".
           SELECT U1 ASSIGN TO "GR3BIG1.DAT".
           SELECT U2 ASSIGN TO "GR3BIG2.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC 9.
          05 SF PIC 9.
          05 SN PIC 9(5).
       FD U1.
       01 R1 PIC X(7).
       FD U2.
       01 R2 PIC X(7).
       WORKING-STORAGE SECTION.
       01 WT.
          05 WE OCCURS 200 TIMES.
             10 WK PIC 9.
             10 WN PIC 9(5).
       01 REC.
          05 RK PIC 9.
          05 RFF PIC 9.
          05 RN PIC 9(5).
       01 PREV.
          05 PK PIC 9.
          05 PFF PIC 9.
          05 PN PIC 9(5).
       01 N PIC 9(5).
       01 CNT PIC 9(5).
       01 BAD PIC 9(5).
       01 E PIC X.
       01 BAD-E PIC Z(4)9.
       01 CNT-E PIC Z(4)9.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT U1 U2
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 9000
               MOVE 1 TO RK
               IF FUNCTION MOD (N 3) = 0 MOVE 2 TO RK END-IF
               IF FUNCTION MOD (N 7) = 0 MOVE 3 TO RK END-IF
               MOVE N TO RN
               MOVE 1 TO RFF
               MOVE REC TO R1
               WRITE R1
               MOVE 2 TO RFF
               MOVE REC TO R2
               WRITE R2
           END-PERFORM
           CLOSE U1 U2
           SORT SW ON DESCENDING KEY SK
               WITH DUPLICATES IN ORDER
               USING U2 U1
               OUTPUT PROCEDURE IS CHECK-FILES
           MOVE BAD TO BAD-E
           MOVE CNT TO CNT-E
           DISPLAY "FILE BAD=" BAD-E " N=" CNT-E
           SORT SW ON DESCENDING KEY SK
               WITH DUPLICATES IN ORDER
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS CHECK-RELEASED
           MOVE BAD TO BAD-E
           MOVE CNT TO CNT-E
           DISPLAY "RELEASED BAD=" BAD-E " N=" CNT-E
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 200
               MOVE 1 TO WK (N)
               IF FUNCTION MOD (N 3) = 0 MOVE 2 TO WK (N) END-IF
               MOVE N TO WN (N)
           END-PERFORM
           SORT WE ON DESCENDING KEY WK WITH DUPLICATES IN ORDER
           MOVE 0 TO BAD
           PERFORM VARYING N FROM 2 BY 1 UNTIL N > 200
               IF WK (N) = WK (N - 1) AND WN (N) < WN (N - 1)
                   ADD 1 TO BAD
               END-IF
               IF WK (N) > WK (N - 1)
                   ADD 1 TO BAD
               END-IF
           END-PERFORM
           MOVE BAD TO BAD-E
           DISPLAY "TABLE BAD=" BAD-E
           STOP RUN.
       FEED SECTION.
       FEED-P.
           PERFORM VARYING N FROM 200 BY -1 UNTIL N = 0
               MOVE 1 TO SK
               IF FUNCTION MOD (N 2) = 0 MOVE 2 TO SK END-IF
               MOVE 0 TO SF
               MOVE N TO SN
               RELEASE SR
           END-PERFORM.
       CHECK-FILES SECTION.
       CHECK-FILES-P.
           MOVE "N" TO E
           MOVE 0 TO BAD CNT
           MOVE "9999999" TO PREV
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END
                       ADD 1 TO CNT
                       IF SK > PK
                           ADD 1 TO BAD
                       END-IF
                       IF SK = PK AND SF > PFF
                           ADD 1 TO BAD
                       END-IF
                       IF SK = PK AND SF = PFF AND SN NOT > PN
                           ADD 1 TO BAD
                       END-IF
                       MOVE SR TO PREV
               END-RETURN
           END-PERFORM.
       CHECK-RELEASED SECTION.
       CHECK-RELEASED-P.
           MOVE "N" TO E
           MOVE 0 TO BAD CNT
           MOVE "9999999" TO PREV
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END
                       ADD 1 TO CNT
                       IF SK > PK
                           ADD 1 TO BAD
                       END-IF
                       IF SK = PK AND SN NOT < PN
                           ADD 1 TO BAD
                       END-IF
                       MOVE SR TO PREV
               END-RETURN
           END-PERFORM.
