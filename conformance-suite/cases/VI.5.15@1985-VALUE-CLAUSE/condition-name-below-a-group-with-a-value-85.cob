      *>--- conformance-case
      *> id: condition-name-below-a-group-with-a-value-85
      *> rules: [1985-GR-VI.5.15.6-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.6 GR3: "The VALUE clause cannot be stated at the
      *> subordinate levels within this group." The VALUE clause of a
      *> condition-name is of another kind: "the VALUE clause must be
      *> used in condition-name entries" (§1985:VI.5.15.6 GR1c), and a
      *> condition-name is no level of the group. So A may have the
      *> condition-name A-AB although its group has a VALUE clause.
      *> A holds the first two characters of the literal and B the rest:
      *> the condition is true. After the move it is false.
      *> Fails if the compiler refuses every VALUE clause below the
      *> group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006VG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G VALUE "ABCD".
           05  A PIC X(2).
               88  A-AB VALUE "AB".
           05  B PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           IF A-AB DISPLAY "TRUE " B ELSE DISPLAY "FALSE " B.
           MOVE "XY" TO A.
           IF A-AB DISPLAY "TRUE " B ELSE DISPLAY "FALSE " B.
           STOP RUN.
