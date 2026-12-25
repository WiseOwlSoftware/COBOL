      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-1
      *> rules: [2002-GR-7.1.2.3-1, 2014-GR-7.2.2.3-7,
      *>    2002-GR-7.1.2.3-7]
      *> accept: [2002, 2014]
      *> files: [CPYA1.cpy, CPYB1.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.3 GR1 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the confirm record (CONFIRMED) of the
      *> suite-2002 run, its library texts renamed apart from another
      *> test's of the folder by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COPYT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPYA1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY CPYB1.
           STOP RUN.
