      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_68
      *> rules: [2002-GR-14.5.12.1.5-T14.68, 2014-GR-14.6.12.1.5-T14.79]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 68 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WITNESS.
       PROCEDURE DIVISION.
       >>TURN EC-RAISING CHECKING OFF
       MAIN-PARA.
           DISPLAY 'EC-RAISING ACCEPTED'
           STOP RUN.
