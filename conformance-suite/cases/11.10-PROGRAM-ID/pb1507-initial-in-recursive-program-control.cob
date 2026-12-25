*>--- conformance-case
*> id: pb1507-initial-in-recursive-program-control
*> rules: [SR-11.10.3-5, 2014-SR-11.10.2-5, 2002-SR-11.9.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1507-initial-in-recursive-program:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5O1507K IS RECURSIVE.
       PROCEDURE DIVISION.
           DISPLAY "OUT"
           CALL "S5I1507K"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5I1507K.
       PROCEDURE DIVISION.
           DISPLAY "CONTROL"
           GOBACK.
       END PROGRAM S5I1507K.
       END PROGRAM S5O1507K.
