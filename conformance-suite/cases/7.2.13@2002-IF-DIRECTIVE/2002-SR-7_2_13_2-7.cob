      *>--- conformance-case
      *> id: 2002-SR-7_2_13_2-7
      *> rules: [2002-SR-7.2.13.2-7]
      *> accept: [2002]
      *> files: [INNER.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.13.2 SR7 (IF directive). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFDIR.
       >>DEFINE FLAGA AS 1
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF FLAGA = 1
           DISPLAY "OUTER-TRUE"
           COPY INNER.
       >>ELSE
           DISPLAY "OUTER-FALSE"
       >>END-IF
           STOP RUN.
