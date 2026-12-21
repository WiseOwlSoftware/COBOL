      *>--- conformance-case
      *> id: SR-14_2_2-9
      *> rules: [SR-14.2.2-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.2.2 SR9 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:14.2.2
      *> SR9) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN1.
       PROCEDURE DIVISION.
           CALL "SUB1"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAIN1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       PROCEDURE DIVISION RAISING I1.
           DISPLAY "IN SUB1"
           GOBACK.
       END PROGRAM SUB1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       END INTERFACE I1.
