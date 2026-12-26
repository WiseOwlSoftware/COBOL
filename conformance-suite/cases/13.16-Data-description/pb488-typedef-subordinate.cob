*>--- conformance-case
*> id: pb488-typedef-subordinate
*> rules: [2002-SR-13.14.2-14, 2014-SR-13.16.2-15, SR-13.16.3-15,
*>    2014-GR-13.18.33.3-1, 2014-GR-13.12-p1, GR-13.12-p1]
*> flag: {kind: syntax, at: {from: 2002}, why: "The level-number of the entry is written"}
*> control: pb488-typedef-subordinate-ok
*> source-format: free
*>---
*> ISO 1989:2023 13.16.3 syntax rule 15's LEVEL-NUMBER half, subordinate spelling - a TYPEDEF clause on an
*> entry that lands under an open parent, whose level-number is by construction not 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-TYPEDEF-SUBORDINATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T IS TYPEDEF PIC X(3).  *> <<
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
