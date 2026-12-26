      *>--- conformance-case
      *> id: return-into-a-record-of-the-same-record-area
      *> rules: [2002-SR-14.8.32.2-1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: return-into-a-record-of-the-same-record-area-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.32.2 SR1: "The storage area associated with
      *> identifier-1 and the record area associated with file-name-1
      *> shall not be the same storage area."
      *> G-REC is a record of another file, and the SAME RECORD AREA
      *> clause gives F and G one record area: "This is equivalent to an
      *> implicit redefinition of the area" (§1985:VII.2.13.4 GR2,
      *> §2002:12.3.6.3 GR2). A compiler that compares only the records
      *> of the file of the statement accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031ST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m1031stf.dat".
           SELECT G ASSIGN TO "m1031stg.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F G.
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
<<         RETURN F INTO G-REC AT END DISPLAY "NO RECORD".
           DISPLAY G-REC.
