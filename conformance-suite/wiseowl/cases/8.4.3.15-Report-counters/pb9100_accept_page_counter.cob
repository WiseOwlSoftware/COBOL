      *>--- conformance-case
      *> id: pb9100_accept_page_counter
      *> rules: [2014-SR-8.4.2.15.2-1, SR-8.4.3.15.3-1]
      *> accept: {from: 2002}
      *> stdin: pb9100_accept_page_counter.txt
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9100. In the procedure division PAGE-COUNTER may
      *> be referenced in any context where an integer data item may
      *> appear (§2014:8.4.2.15.2 SR1), and SR3 bars only
      *> LINE-COUNTER from a receiving operand, so ACCEPT
      *> PAGE-COUNTER is legal. A sum counter is a receiver of the
      *> same kind: a conceptual data item with no storage of the
      *> program.
      *> Two lines of input: 0000000012 for PAGE-COUNTER (ten digits,
      *> the description of determination D-COUNTER-REGISTERS) and
      *> 0034 for the sum counter SC (the four digits of its PICTURE,
      *> §2014:13.18.54.3 GR1).
      *> PAGE and SUM would hold 1 and 0 if the transfer were lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9100A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb9100a.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD  R1 CONTROL FINAL PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "DET".
       01  C1 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 SC COLUMN 1 PIC 9999 SUM N.
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPTF
           INITIATE R1
           ACCEPT PAGE-COUNTER
           ADD 1 TO PAGE-COUNTER
           MOVE PAGE-COUNTER TO N
           DISPLAY "PAGE " N
           ACCEPT SC
           MOVE SC TO N
           DISPLAY "SUM " N
           TERMINATE R1
           CLOSE RPTF
           STOP RUN.
