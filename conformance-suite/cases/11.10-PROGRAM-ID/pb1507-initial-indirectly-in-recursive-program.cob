*>--- conformance-case
*> id: pb1507-initial-indirectly-in-recursive-program
*> rules: [SR-11.10.3-5, 2014-SR-11.10.2-5, 2002-SR-11.9.2-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1507-initial-indirectly-in-recursive-program-control
*> source-format: free
*>---
*> §2023:11.10.3 SR5 (§2014:11.10.2 SR5, §2002:11.9.2 SR5): "The
*> INITIAL clause shall not be specified if any program that
*> directly or indirectly contains this program is a recursive
*> program." S5A1507 is recursive and contains S5C1507 indirectly:
*> S5B1507, which has no attribute, stands between the two. Fails
*> if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5A1507 IS RECURSIVE.
       PROCEDURE DIVISION.
           CALL "S5B1507"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5B1507.
       PROCEDURE DIVISION.
           CALL "S5C1507"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5C1507 IS INITIAL.  *> <<
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           GOBACK.
       END PROGRAM S5C1507.
       END PROGRAM S5B1507.
       END PROGRAM S5A1507.
