      *>--- conformance-case
      *> id: GR-7_3_16_4-3
      *> rules: [GR-7.3.16.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.16.4 GR3 (IF directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.16.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE MYVAR AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFDIRF.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF MYVAR = 2
           DISPLAY "TEXT-1 INCLUDED"
       >>ELSE
           DISPLAY "TEXT-2 INCLUDED"
       >>END-IF
           DISPLAY "DONE"
           STOP RUN.
