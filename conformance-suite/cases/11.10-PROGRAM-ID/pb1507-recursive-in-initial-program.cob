*>--- conformance-case
*> id: pb1507-recursive-in-initial-program
*> rules: [SR-11.10.3-6, 2014-SR-11.10.2-6, 2002-SR-11.9.2-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1507-recursive-in-initial-program-control
*> source-format: free
*>---
      *> kb/Work PB1507 - 11.10.3 SR6: "The RECURSIVE clause shall not be specified if any program that directly or
      *>   indirectly contains this program is an initial program." S6I1507 is RECURSIVE and is contained in the
      *>   INITIAL S6O1507. COBOL2755.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6O1507 IS INITIAL.
       PROCEDURE DIVISION.
           DISPLAY "OUT"
           CALL "S6I1507"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6I1507 IS RECURSIVE. *> <<
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           GOBACK.
       END PROGRAM S6I1507.
       END PROGRAM S6O1507.
