*>--- conformance-case
*> id: pb646-numeric-edited-value-national-class
*> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-4]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb646-numeric-edited-value-national-class-ok
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR7: "If the item is of category numeric-edited
      *> and the literal is of class alphanumeric or national, the class of
      *> the literal shall conform to that of the data item, if the class
      *> is otherwise undefined, then the class of the data item shall be
      *> that of the literal."
      *> This leg: a national literal for a numeric-edited item of class
      *> alphanumeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB646VC2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-DE PIC ZZ9 USAGE DISPLAY VALUE N"  1". *> <<
PROCEDURE DIVISION.
MAIN.
           DISPLAY "DONE".
    STOP RUN.
