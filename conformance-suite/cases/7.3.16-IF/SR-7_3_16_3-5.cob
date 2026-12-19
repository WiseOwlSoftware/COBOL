      *>--- conformance-case
      *> id: SR-7_3_16_3-5
      *> rules: [SR-7.3.16.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.16.3 SR5 (IF directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>DEFINE MYVAR AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDIFT.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF MYVAR = 1
           DISPLAY "DEFINED ONE"
       >>ELSE
           DISPLAY "OTHER"
       >>END-IF
           DISPLAY "AFTER"
           STOP RUN.
