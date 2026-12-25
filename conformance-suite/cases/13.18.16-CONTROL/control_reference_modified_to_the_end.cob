      *>--- conformance-case
      *> id: control_reference_modified_to_the_end
      *> rules: [SR-13.18.16.3-4, 2002-SR-13.16.15.2-4,
      *>    2014-SR-13.18.16.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.16.2 SR4 (§2002:13.16.15.2 SR4, §2023:13.18.16.3
      *> SR4): "Data-name-1 may be reference modified. If it is,
      *> leftmost-position and length shall be integer literals." The
      *> length is optional (§2014:8.4.2.3.1, §2002:8.4.2.3.1), and the
      *> rule does not ask for it. The control is W-KEY (3:), positions
      *> 3 to 6.
      *> A USE BEFORE REPORTING procedure shows each control footing
      *> with the prior value of the control: the change of AB to CD in
      *> positions 1 and 2 prints none, 0001 to 0002 prints the footing
      *> of 0001, and TERMINATE prints that of 0002. LINE-COUNTER
      *> counts one line a detail and one a footing: 1, 2, 4.
      *> Fails if the length is required, or if the whole item is the
      *> control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLREFE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ctlrefe.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 W-KEY  PIC X(6).
       01 W-LINE PIC Z9.
       REPORT SECTION.
       RD R-1 CONTROL IS W-KEY (3:) PAGE LIMIT IS 60 LINES.
       01 DE-1 TYPE DETAIL LINE PLUS 1.
          03 COLUMN 1 PIC X(6) SOURCE W-KEY.
       01 CF-1 TYPE CONTROL FOOTING W-KEY (3:) LINE PLUS 1.
          03 COLUMN 1 PIC X(4) SOURCE W-KEY (3:).
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-S SECTION.
           USE BEFORE REPORTING CF-1.
       CF-P.
           DISPLAY "FOOTING " W-KEY (3:).
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           MOVE "AB0001" TO W-KEY
           PERFORM DETAIL-P
           MOVE "CD0001" TO W-KEY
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
