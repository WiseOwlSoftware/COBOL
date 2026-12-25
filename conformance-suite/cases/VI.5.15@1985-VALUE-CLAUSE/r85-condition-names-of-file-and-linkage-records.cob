      *>--- conformance-case
      *> id: r85-condition-names-of-file-and-linkage-records
      *> rules: [1985-GR-VI.5.15.6-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.6 GR1: "In the File Section, the VALUE clause
      *> may be used only in condition-name entries", and "In the
      *> Linkage Section, the VALUE clause may be used only in
      *> condition-name entries." Both kinds of entry are written here.
      *> The condition-name of the file's record is true for the value
      *> moved to the record and false for another; so is the one of
      *> the linkage item, for the arguments of two calls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VCNF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p85vcnf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
           88  R-YES VALUE "ABCD".
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "ABCD" TO R.
           PERFORM SHOW-R.
           MOVE "ABCE" TO R.
           PERFORM SHOW-R.
           CLOSE F.
           CALL "P85VCNS" USING W.
           MOVE 7 TO W.
           CALL "P85VCNS" USING W.
           STOP RUN.
       SHOW-R.
           IF R-YES DISPLAY "F YES" ELSE DISPLAY "F NO".
       END PROGRAM P85VCNF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VCNS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC 9.
           88  L-YES VALUE 6 THRU 8.
       PROCEDURE DIVISION USING L.
       P1.
           IF L-YES DISPLAY "L YES" ELSE DISPLAY "L NO".
           EXIT PROGRAM.
       END PROGRAM P85VCNS.
