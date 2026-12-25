*>--- conformance-case
*> id: pb646-national-numeric-edited-value-class
*> rules: [SR-13.18.63.3-7]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb646-national-numeric-edited-value-class-ok
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR7: "If the item is of category numeric-edited
      *> and the literal is of class alphanumeric or national, the class of
      *> the literal shall conform to that of the data item, if the class
      *> is otherwise undefined, then the class of the data item shall be
      *> that of the literal."
      *> This leg: an alphanumeric literal for a numeric-edited item of
      *> usage NATIONAL.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB646VC1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-NE PIC ZZ9 USAGE NATIONAL VALUE "  1". *> <<
PROCEDURE DIVISION.
MAIN.
           DISPLAY "DONE".
    STOP RUN.
