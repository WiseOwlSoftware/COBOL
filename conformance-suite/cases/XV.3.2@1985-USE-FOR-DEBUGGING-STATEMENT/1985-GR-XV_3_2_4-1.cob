      *>--- conformance-case
      *> id: 1985-GR-XV_3_2_4-1
      *> rules: [1985-GR-XV.3.2.4-1, 1985-SR-XV.3.2.3-2]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: its expected lines come from a debugging section,
      *>   which runs only while the object time switch is on, and "This switch
      *>   cannot be addressed in the program; it is controlled outside the
      *>   COBOL environment" (§1985:XV.1.3.4 p1).
      *> §1985:XV.3.2.4 GR1 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> It is also the legal form of §1985:XV.3.2.3 SR2: "Except in
      *> the USE FOR DEBUGGING statement itself, there must be no
      *> reference to any non-declarative procedure within the
      *> debugging section." MAIN-PARA is named only in the USE FOR
      *> DEBUGGING statement, and the section's PERFORM names ERR-PARA,
      *> a declarative procedure (SR4 allows it with a PERFORM). WiseOwl
      *> warns (COBOL2375) on a PERFORM MAIN-PARA in its place
      *> (docs/CONFORMANCE.md D-DECLREF; kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGGR1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       WORKING-STORAGE SECTION.
       01  WATCHED PIC X VALUE SPACE.
       01  CNT     PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-SECT SECTION.
           USE FOR DEBUGGING ON ERR-PARA MAIN-PARA WATCHED.
       DBG-PARA.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "DEBUG " CNT-E " [" DEBUG-NAME "]".
           IF CNT = 1
               MOVE "X" TO WATCHED
               PERFORM ERR-PARA.
       ERR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ERR-PARA.
           DISPLAY "ERR-PARA".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "MAIN " WATCHED.
           MOVE "Y" TO WATCHED.
           STOP RUN.
