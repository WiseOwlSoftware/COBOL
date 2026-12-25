*>--- conformance-case
*> id: pb1507-initial-indirectly-in-recursive-program-control
*> rules: [SR-11.10.3-5, 2014-SR-11.10.2-5, 2002-SR-11.9.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1507-initial-indirectly-in-recursive-program:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5A1507K IS RECURSIVE.
       PROCEDURE DIVISION.
           CALL "S5B1507K"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5B1507K.
       PROCEDURE DIVISION.
           CALL "S5C1507K"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5C1507K.
       PROCEDURE DIVISION.
           DISPLAY "CONTROL"
           GOBACK.
       END PROGRAM S5C1507K.
       END PROGRAM S5B1507K.
       END PROGRAM S5A1507K.
