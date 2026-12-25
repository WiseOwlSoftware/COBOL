      *>--- conformance-case
      *> id: r85-control-footing-on-the-footing-line
      *> rules: [1985-SR-XIII.3.8.3-8, 1985-GR-XIII.3.10.8-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.3 SR8d: a control footing lies in the lines "from
      *> the line number specified by integer-3 to the line number
      *> specified by integer-5, inclusive." §1985:XIII.3.10.8 GR2: "The
      *> last line number on which a control footing report group can be
      *> presented is the line number specified by the FOOTING phrase of
      *> the PAGE clause." FOOTING is 15 and the control footing has LINE
      *> 15. The detail is on line 5; TERMINATE presents the control
      *> footing on the same page, so LINE-COUNTER is 15 after it. A
      *> compiler that takes the bound as exclusive, or LAST DETAIL 12 as
      *> the bound, refuses the program or moves the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21CFL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M21CFL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  KA PIC X VALUE "1".
       01  W-N PIC 99.
       01  W-X REDEFINES W-N PIC XX.
       REPORT SECTION.
       RD  R1 CONTROL IS KA PAGE LIMIT 20 LINES HEADING 2
               FIRST DETAIL 5 LAST DETAIL 12 FOOTING 15.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  CF-1 TYPE CF KA.
           02  LINE 15 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO W-N.
           DISPLAY "DETAIL " W-X.
           TERMINATE R1.
           MOVE LINE-COUNTER TO W-N.
           DISPLAY "FOOTING " W-X.
           MOVE PAGE-COUNTER TO W-N.
           DISPLAY "PAGE " W-X.
           CLOSE PRT.
           STOP RUN.
