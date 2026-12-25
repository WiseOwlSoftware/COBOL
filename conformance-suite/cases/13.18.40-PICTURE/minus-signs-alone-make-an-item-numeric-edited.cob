      *>--- conformance-case
      *> id: minus-signs-alone-make-an-item-numeric-edited
      *> rules: [2002-GR-13.16.38.3-12, 2014-GR-13.18.40.3-12,
      *>    GR-13.18.40.4-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR12 (§2014:13.18.40.3 GR12,
      *> §2023:13.18.40.4 GR13): a numeric-edited item has "at least
      *> two identical symbols from the set '+', '-', currency symbol".
      *> E3 and E2 have symbols '-' only, three and two; no Z, *, or 9.
      *> A MOVE to them edits: the minus sign floats to the place
      *> before the first digit, a positive value has a space there,
      *> and an item in which all digits are places of the string is
      *> spaces for the value zero.
      *> A numeric-edited item is de-edited by a MOVE to a numeric
      *> item, which shows its category: -45 and -6 again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINUSED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E3 PIC ---.
       01  E2 PIC --.
       01  N  PIC S99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -5 TO E3.
           DISPLAY "[" E3 "]".
           MOVE 45 TO E3.
           DISPLAY "[" E3 "]".
           MOVE 0 TO E3.
           DISPLAY "[" E3 "]".
           MOVE -45 TO E3.
           DISPLAY "[" E3 "]".
           MOVE E3 TO N.
           IF N = -45 DISPLAY "DE-EDITED -45" END-IF.
           MOVE 7 TO E2.
           DISPLAY "[" E2 "]".
           MOVE -6 TO E2.
           DISPLAY "[" E2 "]".
           MOVE E2 TO N.
           IF N = -6 DISPLAY "DE-EDITED -6" END-IF.
           STOP RUN.
