      *>--- conformance-case
      *> id: release-from-a-record-of-the-same-record-area-control
      *> rules: [2002-SR-14.8.30.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of release-from-a-record-of-the-same-record-area:
      *> the program has no SAME RECORD AREA clause, so G-REC has a
      *> storage area of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031SLC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m1031slcf.dat".
           SELECT G ASSIGN TO "m1031slcg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  F.
       01  F-REC.
           05  F-K PIC 9.
           05  F-D PIC X(3).
       FD  G.
       01  G-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT G.
           SORT F ASCENDING KEY F-K
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           CLOSE G.
           DISPLAY "DONE".
           STOP RUN.
       FEED SECTION.
       F1.
           MOVE "2REC" TO G-REC.
           RELEASE F-REC FROM G-REC.
       DRAIN SECTION.
       D1.
           RETURN F AT END DISPLAY "NO RECORD".
           DISPLAY F-REC.
