*>--- conformance-case
*> id: pb1303-local-typedef-not-inherited
*> rules: [GR-13.18.58.4-3, SR-8.4.6.2.1-p1, GR-8.4.6.2.2-p2,
*>    2014-GR-13.18.58.3-3, 2002-GR-13.16.56.3-3, 2014-GR-8.4.5.1.1-p2]
*> flag: {kind: syntax, at: {from: 2002}, why: "a TYPE clause that names no type of the program is found at compile time"}
*> control: pb1303-local-typedef-not-inherited-control
*> source-format: free
*>---
*> §2023:13.18.58.4 GR3 (§2014:13.18.58.3 GR3, §2002:13.16.56.3 GR3): "The GLOBAL clause applies to the scope of the
*> type-name." T is described without the clause, so it is a local name of PB1303N1, and the TYPE clause of the contained
*> program finds no type T. The control describes T with GLOBAL. Fails if a contained program finds every type-name of
*> the program that contains it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1303N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 A PIC X(2) VALUE "GL".
       PROCEDURE DIVISION.
           CALL "INNER1303"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER1303.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R TYPE T. *> <<
       PROCEDURE DIVISION.
           DISPLAY A OF R
           GOBACK.
       END PROGRAM INNER1303.
       END PROGRAM PB1303N1.
