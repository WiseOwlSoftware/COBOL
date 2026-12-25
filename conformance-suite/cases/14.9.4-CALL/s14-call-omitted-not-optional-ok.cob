      *>--- conformance-case
      *> id: s14-call-omitted-not-optional-ok
      *> rules: [2002-SR-14.8.4.2-21, 2014-SR-14.9.4.2-24,
      *>    SR-14.9.4.3-24]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-omitted-not-optional:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OMIT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14OMITS-C" AS NESTED USING W-A W-A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14OMITS-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-C PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL L-A L-B OPTIONAL L-C.
       P1.
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           GOBACK.
       END PROGRAM S14OMITS-C.
       END PROGRAM S14OMIT-C.
