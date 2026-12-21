      *>--- conformance-case
      *> id: FMT-7_3_8_4_2
      *> rules: [FMT-7.3.8.4.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.8.4.2 (Defined condition). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.8.4.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE FLAGA AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFCOND.
       PROCEDURE DIVISION.
       >>IF FLAGA IS DEFINED
           DISPLAY "FLAGA DEFINED"
       >>ELSE
           DISPLAY "FLAGA NOT DEFINED"
       >>END-IF
       >>IF FLAGB IS NOT DEFINED
           DISPLAY "FLAGB NOT DEFINED"
       >>ELSE
           DISPLAY "FLAGB DEFINED"
       >>END-IF
       >>IF FLAGB IS DEFINED
           DISPLAY "WRONG"
       >>END-IF
           STOP RUN.
       END PROGRAM DEFCOND.
