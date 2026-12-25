      *>--- conformance-case
      *> id: SR-14_8_3_3-p1-reverse-ok
      *> rules: [2002-SR-14.7.2.2-p1, 2014-SR-14.8.2.2-p1,
      *>    SR-14.8.3.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of SR-14_8_3_3-p1-reverse:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETOBJ2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       M-P.
           CALL "RETSUB8-C" AS NESTED RETURNING A
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSUB8-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING L.
       S-P.
           GOBACK.
       END PROGRAM RETSUB8-C.
       END PROGRAM RETOBJ2-C.
