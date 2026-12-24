      *>--- conformance-case
      *> id: w85_pb7035_debugging_sum_counter
      *> rules: [1985-SR-XV.3.2.3-9]
      *> accept: [85]
      *> requires: [A.4.11, use-for-debugging-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. Every expected line past the main
      *> path is printed by a debugging section, and the debugging
      *> sections run only where the object time switch is on, which
      *> "cannot be addressed in the program; it is controlled outside
      *> the COBOL environment" (§1985:XV.1.3.4): with the switch off a
      *> conforming implementation shows none of them.
      *>
      *> 85-only witness (kb/Work PB7035): the one Report Section item
      *> a USE FOR DEBUGGING statement may name. §1985:XV.3.2.3 SR9
      *> "Identifier-1 must not reference any data item defined in the
      *> Report Section except sum counters." SC, the sum counter of
      *> the final control footing, is named in USE FOR DEBUGGING ON
      *> ALL REFERENCES OF SC. §1985:XV.3.2.4 GR5d runs the debugging
      *> section immediately after the execution of the MOVE, the one
      *> statement that explicitly references SC, so the program
      *> shows D SC once, between its two lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPF ASSIGN TO "P7035RF".
       DATA DIVISION.
       FILE SECTION.
       FD  REPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  AMT PIC 9 VALUE 3.
       01  X   PIC 99.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9 SOURCE AMT.
       01  TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 SC COLUMN 1 PIC 99 SUM AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF SC.
       D-BODY.
           DISPLAY "D " DEBUG-NAME(1:2).
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT REPF.
           INITIATE RPT.
           GENERATE DL.
           DISPLAY "BEFORE".
           MOVE SC TO X.
           DISPLAY "AFTER".
           TERMINATE RPT.
           CLOSE REPF.
           STOP RUN.
