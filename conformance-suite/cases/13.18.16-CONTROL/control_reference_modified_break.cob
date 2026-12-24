      *>--- conformance-case
      *> id: control_reference_modified_break
      *> rules: [SR-13.18.16.3-4, 2002-SR-13.16.15.2-4,
      *>    2014-SR-13.18.16.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.16.2 SR4: "Data-name-1 may be reference modified.
      *> If it is, leftmost-position and length shall be integer
      *> literals." The control is W-KEY (1:2), so a change in
      *> positions 3 to 6 is no control break and a change in 1 or 2 is
      *> one.
      *> A USE BEFORE REPORTING procedure shows each control footing
      *> with the prior value of the control: the change 0001 to 0002
      *> prints none, AB to CD prints the footing of AB, and TERMINATE
      *> prints that of CD. LINE-COUNTER counts one line a detail and
      *> one a footing: 1, 2, 4. Fails if the whole item is the
      *> control: the second GENERATE would print a footing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLREFM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ctlrefm.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W-KEY  PIC X(6).
       01  W-LINE PIC Z9.
       REPORT SECTION.
       RD  R-1 CONTROL IS W-KEY (1:2) PAGE LIMIT IS 60 LINES.
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(6) SOURCE W-KEY.
       01  CF-1 TYPE CONTROL FOOTING W-KEY (1:2) LINE PLUS 1.
           03  COLUMN 1 PIC X(2) SOURCE W-KEY (1:2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-S SECTION.
           USE BEFORE REPORTING CF-1.
       CF-P.
           DISPLAY "FOOTING " W-KEY (1:2).
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           MOVE "AB0001" TO W-KEY
           PERFORM DETAIL-P
           MOVE "AB0002" TO W-KEY
           PERFORM DETAIL-P
           MOVE "CD0002" TO W-KEY
           PERFORM DETAIL-P
           TERMINATE R-1
           CLOSE PRT
           STOP RUN.
       DETAIL-P.
           GENERATE DE-1
           MOVE LINE-COUNTER TO W-LINE
           DISPLAY W-KEY " LINE " W-LINE.
