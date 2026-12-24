      *>--- conformance-case
      *> id: w85_pb7024_debugging_sum_counter_switch_free
      *> rules: [1985-SR-XV.3.2.3-9]
      *> accept: [85]
      *> requires: [A.4.11, use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> 85-only portable witness (kb/Work PB7024): the one Report
      *> Section item a USE FOR DEBUGGING statement may name is
      *> accepted there. §1985:XV.3.2.3 SR9 "Identifier-1 must not
      *> reference any data item defined in the Report Section except
      *> sum counters." SC, the sum counter of the final control
      *> footing, is named in USE FOR DEBUGGING ON ALL REFERENCES OF
      *> SC.
      *> Whether the debugging section runs is the object time
      *> switch's, which "cannot be addressed in the program; it is
      *> controlled outside the COBOL environment" (§1985:XV.1.3.4).
      *> So the section writes only SEEN, which nothing shows, and
      *> the lines below are the same with the switch on or off: the
      *> syntax rule is kept at compile time either way.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7024G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPF ASSIGN TO "P7024RF".
       DATA DIVISION.
       FILE SECTION.
       FD  REPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  SEEN PIC X(30) VALUE SPACES.
       01  AMT  PIC 9 VALUE 3.
       01  X    PIC 99.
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
           MOVE DEBUG-NAME TO SEEN.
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
