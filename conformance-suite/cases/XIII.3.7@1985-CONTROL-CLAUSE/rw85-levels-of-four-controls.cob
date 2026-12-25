      *>--- conformance-case
      *> id: rw85-levels-of-four-controls
      *> rules: [1985-GR-XIII.3.7.4-1, 1985-GR-XIII.3.7.4-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.7.4 GR1: FINAL "is the highest control, data-
      *> name-1 is the major control, the next recurrence of data-
      *> name-1 is an intermediate control, etc. The last recurrence of
      *> data-name-1 is the minor control." A control break produces
      *> the footings from the minor level up to the level of the break
      *> (§1985:XIII.3.20.4 GR10), each named by its USE procedure. A
      *> change of KC, the minor control, gives one footing, a change
      *> of KB, the intermediate one, two, a change of KA, the major
      *> one, three, and TERMINATE all four. Fails if the controls have
      *> another order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AR04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85AR04.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  KA      PIC X VALUE "1".
       01  KB      PIC X VALUE "1".
       01  KC      PIC X VALUE "1".
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL KA KB KC.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       01  CF-C TYPE CF KC LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "C".
       01  CF-B TYPE CF KB LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "B".
       01  CF-A TYPE CF KA LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       01  CF-F TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE BEFORE REPORTING CF-C.
       D-1-P.
           DISPLAY "FOOTING OF KC".
       D-2 SECTION.
           USE BEFORE REPORTING CF-B.
       D-2-P.
           DISPLAY "FOOTING OF KB".
       D-3 SECTION.
           USE BEFORE REPORTING CF-A.
       D-3-P.
           DISPLAY "FOOTING OF KA".
       D-4 SECTION.
           USE BEFORE REPORTING CF-F.
       D-4-P.
           DISPLAY "FOOTING OF FINAL".
       END DECLARATIVES.
       M-1 SECTION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE "2" TO KC.
           DISPLAY "KC CHANGED".
           GENERATE DE-1.
           MOVE "2" TO KB.
           DISPLAY "KB CHANGED".
           GENERATE DE-1.
           MOVE "2" TO KA.
           DISPLAY "KA CHANGED".
           GENERATE DE-1.
           DISPLAY "TERMINATE".
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
