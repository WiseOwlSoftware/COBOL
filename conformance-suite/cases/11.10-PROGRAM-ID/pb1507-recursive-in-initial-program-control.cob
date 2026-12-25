*>--- conformance-case
*> id: pb1507-recursive-in-initial-program-control
*> rules: [SR-11.10.3-6, 2014-SR-11.10.2-6, 2002-SR-11.9.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1507-recursive-in-initial-program:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6O1507K IS INITIAL.
       PROCEDURE DIVISION.
           DISPLAY "OUT"
           CALL "S6I1507K"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6I1507K.
       PROCEDURE DIVISION.
           DISPLAY "CONTROL"
           GOBACK.
       END PROGRAM S6I1507K.
       END PROGRAM S6O1507K.
