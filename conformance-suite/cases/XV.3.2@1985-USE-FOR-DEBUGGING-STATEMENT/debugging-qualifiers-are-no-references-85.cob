      *>--- conformance-case
      *> id: debugging-qualifiers-are-no-references-85
      *> rules: [1985-GR-XV.3.2.4-9]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002,
      *>    communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.4 GR9: "A reference to identifier-1, cd-name-1,
      *> file-name-1, or procedure-name-1 as a qualifier does not
      *> constitute reference to that item for the debugging described
      *> in the general rules above."
      *> Each debugging section counts its executions. After the OPEN
      *> statement, which does refer to FF, the counts are set to zero.
      *> The three MOVE statements then name GG, FF and COUT as
      *> qualifiers only, so no section is executed: 0, 0, 0. So the
      *> output is the same with the object time switch of the debugging
      *> facility on or off (§1985:XV.1.3.4); with it on, a compiler
      *> that takes a qualifier for a reference counts 1 or more.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGQUALS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FF ASSIGN TO "DBGQUALS.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FF.
       01  FR.
           05  ITM PIC X(2).
       WORKING-STORAGE SECTION.
       01  GG.
           05  ITM PIC X(2) VALUE "GI".
       01  SHOW PIC X(2).
       01  N-GG PIC 9.
       01  N-FF PIC 9.
       01  N-CD PIC 9.
       01  COUNTS PIC 9B9B9.
       01  ALL-N PIC 9(3).
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT.
       01  CR.
           05  ITM PIC X(2).
           05  FILLER PIC X(21).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-GG SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF GG.
       D-GG-P.
           ADD 1 TO N-GG.
       D-FF SECTION.
           USE FOR DEBUGGING ON FF.
       D-FF-P.
           ADD 1 TO N-FF.
       D-CD SECTION.
           USE FOR DEBUGGING ON COUT.
       D-CD-P.
           ADD 1 TO N-CD.
       END DECLARATIVES.
       M SECTION.
       M-P.
           MOVE 0 TO N-GG N-FF N-CD.
           OPEN OUTPUT FF.
           MOVE 0 TO N-GG N-FF N-CD.
           MOVE ITM OF GG TO ITM OF FF.
           MOVE ITM OF FF TO ITM OF COUT.
           MOVE ITM OF COUT TO SHOW.
           COMPUTE ALL-N = N-GG * 100 + N-FF * 10 + N-CD.
           MOVE ALL-N TO COUNTS.
           DISPLAY SHOW " " COUNTS.
           CLOSE FF.
           STOP RUN.
