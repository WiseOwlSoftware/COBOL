      *>--- conformance-case
      *> id: return-into-a-record-of-the-same-record-area-control
      *> rules: [2002-SR-14.8.32.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of return-into-a-record-of-the-same-record-area:
      *> the program has no SAME RECORD AREA clause, so G-REC has a
      *> storage area of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031STC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m1031stcf.dat".
           SELECT G ASSIGN TO "m1031stcg.dat".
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
           MOVE "1REC" TO F-REC.
           RELEASE F-REC.
       DRAIN SECTION.
       D1.
           RETURN F INTO G-REC AT END DISPLAY "NO RECORD".
           DISPLAY G-REC.
