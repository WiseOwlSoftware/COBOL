*>--- conformance-case
*> id: pb1303-local-typedef-not-inherited
*> rules: [GR-13.18.58.4-3, SR-8.4.6.2.1-p1, GR-8.4.6.2.2-p2,
*>    2014-GR-13.18.58.3-3, 2014-GR-8.4.5.1.1-p2,
*>    2002-GR-13.16.56.3-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the TYPE clause names a type
*>    that no type declaration in its scope defines, which the source shows"}
*> control: pb1303-local-typedef-not-inherited-control
*> source-format: free
*>---
*> §2023:13.18.58.4 GR3: "The GLOBAL clause applies to the scope of the
*> type-name." (§2014:13.18.58.3 GR3, §2002:13.16.56.3 GR3.) A type-name
*> described without the clause is a local name (§2023:8.4.6.2.2), so the
*> contained program that names it has no declaration to find.
*> Fails if each type-name of a program is known in the programs it contains.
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
           DISPLAY "INNER"
           GOBACK.
       END PROGRAM INNER1303.
       END PROGRAM PB1303N1.
