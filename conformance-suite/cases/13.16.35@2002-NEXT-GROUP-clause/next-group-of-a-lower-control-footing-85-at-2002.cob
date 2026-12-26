      *>--- conformance-case
      *> id: next-group-of-a-lower-control-footing-85-at-2002
      *> rules: [2002-GR-13.16.35.3-1, 2014-GR-13.18.37.3-1,
      *>    GR-13.18.37.4-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.16.4 GR3: "The NEXT GROUP clause is ignored by the
      *> report writer control system when it is specified on a control
      *> footing report group that is at a level other than the highest
      *> level at which a control break is detected."
      *> §1985:XIII.3.10.8 GR6 f: for such a footing the final
      *> LINE-COUNTER is "the line number on which the final print line
      *> of the control footing report group was presented", and "For all
      *> other cases the RWCS places the sum of the line number on which
      *> the final print line was presented and the NEXT GROUP integer
      *> into LINE-COUNTER".
      *> RA has no PAGE clause and the controls C-A and C-B. A1: the
      *> detail on line 1. A2: C-B changes alone, the footing CB is on
      *> line 2 and its NEXT GROUP PLUS 3 gives 5, the detail is on line
      *> 6. B2: C-A changes, the highest break; CB is on line 7 and its
      *> NEXT GROUP is ignored, the detail is on line 8.
      *> RB has one control. At TERMINATE its footing is at the highest
      *> level there is: the detail on line 1, the footing on line 2, 2 +
      *> 3 = 5, and the report footing on line 6.
      *> Fails if NEXT GROUP moves the detail of B2 (line 11), or if it
      *> is ignored at A2 (line 3) or at the TERMINATE (line 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "r7kng.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE RA RB.
       WORKING-STORAGE SECTION.
       01  C-A PIC X VALUE "A".
       01  C-B PIC X VALUE "1".
       01  LC  PIC 99.
       01  LC-E PIC Z9.
       REPORT SECTION.
       RD  RA CONTROLS ARE C-A C-B.
       01  DA TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DA".
       01  CB TYPE CF C-B LINE PLUS 1 NEXT GROUP PLUS 3.
           02  COLUMN 1 PIC XX VALUE "CB".
       RD  RB CONTROL IS C-A.
       01  DB TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DB".
       01  CA TYPE CF C-A LINE PLUS 1 NEXT GROUP PLUS 3.
           02  COLUMN 1 PIC XX VALUE "CA".
       01  FB TYPE RF LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "FB".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RA.
           GENERATE DA.
           PERFORM SHOW-A.
           MOVE "2" TO C-B.
           GENERATE DA.
           PERFORM SHOW-A.
           MOVE "B" TO C-A.
           GENERATE DA.
           PERFORM SHOW-A.
           TERMINATE RA.
           INITIATE RB.
           GENERATE DB.
           TERMINATE RB.
           MOVE LINE-COUNTER OF RB TO LC.
           MOVE LC TO LC-E.
           DISPLAY "FOOTING " LC-E.
           CLOSE PRT.
           STOP RUN.
       SHOW-A.
           MOVE LINE-COUNTER OF RA TO LC.
           MOVE LC TO LC-E.
           DISPLAY C-A C-B " " LC-E.
