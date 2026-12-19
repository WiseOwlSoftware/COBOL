      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_24
      *> rules: [2002-GR-C.2.1-T1.24]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 24 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> C.2.1 lists Hangul AC00-D7A3 among characters 'recommended for
      *> use in programming language identifiers' (TR 10176); it is a
      *> recommendation, not a requirement; what the text leaves to the
      *> implementor, which this test does not show: C.2.1 only presents
      *> characters 'recommended' by TR 10176. Which extended letters
      *> may appear in user-defined words, and how source text is
      *> encoded, is left to the implementor, so a compiler may reject
      *> W-가나; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HANGUL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-GANA   PIC X(3) VALUE "ABC".
       01  W-GADA   PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
           DISPLAY W-GANA
           DISPLAY W-GADA
           MOVE W-GANA TO W-GADA
           DISPLAY W-GADA
           STOP RUN.
