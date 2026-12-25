      *>--- conformance-case
      *> id: suite14_read_into_converts
      *> rules: [1985-GR-VII.4.4.4-8, 2002-GR-14.8.29.3-4,
      *>    2014-GR-14.9.29.3-4, GR-14.9.30.4-4, GR-14.9.30.4-6,
      *>    2014-GR-14.9.29.3-6, 2002-GR-14.8.29.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.9.29.3 GR4 b: "The current record is moved from the
      *> record area to the area specified by identifier-1 according to
      *> the rules for the MOVE statement without the CORRESPONDING
      *> phrase."
      *> The record of X is one elementary item, PIC 9(3)V9, that holds
      *> 12.5, so each implied move is elementary and converts: it
      *> edits (ZZ9.9), aligns on the decimal point and truncates (PIC
      *> 9(2)), aligns and fills with zeros (PIC 9(5)V9(3)). A copy of
      *> the four characters 0125 would give other values in all three.
      *> The other editions state the same (§1985:VII.4.4.4 GR8,
      *> §2002:14.8.29.3 GR4, §2023:14.9.30.4 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W43A204F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "w14rdi.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  XR PIC 9(3)V9.
       WORKING-STORAGE SECTION.
       01  T1 PIC ZZ9.9.
       01  T2 PIC 9(2).
       01  T2-E PIC Z9.
       01  T3 PIC 9(5)V9(3).
       01  T3-E PIC ZZZZ9.999.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT X
           MOVE 12.5 TO XR
           WRITE XR
           MOVE 12.5 TO XR
           WRITE XR
           MOVE 12.5 TO XR
           WRITE XR
           CLOSE X
           OPEN INPUT X
           READ X INTO T1
               AT END DISPLAY "AT END"
           END-READ
           DISPLAY T1
           READ X INTO T2
               AT END DISPLAY "AT END"
           END-READ
           MOVE T2 TO T2-E
           DISPLAY T2-E
           READ X INTO T3
               AT END DISPLAY "AT END"
           END-READ
           MOVE T3 TO T3-E
           DISPLAY T3-E
           CLOSE X
           STOP RUN.
