*>--- conformance-case
*> id: dyn_implicit_grow
*> rules: [GR-8.5.1.9.1-1, SR-8.5.1.9.2-p1, GR-8.5.1.9.3-p1,
*>    2014-GR-8.5.1.6.3-p1, 2014-SR-8.5.1.6.3.1-p1,
*>    2014-GR-8.5.1.6.3.2-p1, 2014-GR-8.5.1.6.3-1, GR-8.5.1.9.1-p1]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
      *> OCCURS DYNAMIC implicit growth (ISO 2014 8.5.1.6.3.2, 2023 8.5.1.9.3): a receiving subscript past the current
      *> capacity creates that element, raises the capacity to the subscript and creates the intermediate occurrences.
      *> The capacity is 2 (FROM 2); MOVE 42 TO WS-E (5) makes it 5 and creates occurrences 3 and 4. The table has the
      *> INITIALIZED phrase, so occurrence 3 is initialized WITH FILLER ALL TO VALUE THEN TO DEFAULT (2014 8.5.1.6.3.4,
      *> 2023 8.5.1.9.5) and holds zero; without the phrase its content is undefined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-IMPLICIT-GROW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 10
             INITIALIZED.
       01  WS-E-E1 PIC ZZ9.
       01  WS-E-E2 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 42 TO WS-E (5).
           MOVE WS-CAP TO ED.
           DISPLAY "CAP=[" ED "]".
           MOVE WS-E (5) TO WS-E-E1
           DISPLAY "E5=" WS-E-E1.
           MOVE WS-E (3) TO WS-E-E2
           DISPLAY "E3=" WS-E-E2.
           STOP RUN.
