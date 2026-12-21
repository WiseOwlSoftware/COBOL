      *>--- conformance-case
      *> id: SR-10_7_3-8
      *> rules: [SR-10.7.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:10.7.3 SR8 (End markers). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:10.7.3 SR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBP.
       PROCEDURE DIVISION.
           DISPLAY "MAIN START"
           CALL SUBP
           DISPLAY "MAIN END"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBP"
           GOBACK.
       END PROGRAM SUBP.
