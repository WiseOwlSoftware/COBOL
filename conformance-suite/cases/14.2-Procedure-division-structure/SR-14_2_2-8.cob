      *>--- conformance-case
      *> id: SR-14_2_2-8
      *> rules: [SR-14.2.2-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.2.2 SR8 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text, §2023:14.2.2
      *> SR8) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. MYCLS.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS MYCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCLSTEST.
       PROCEDURE DIVISION.
           CALL "OCLSSUB"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM OCLSTEST.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCLSSUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYCLS.
       PROCEDURE DIVISION RAISING MYCLS.
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM OCLSSUB.
