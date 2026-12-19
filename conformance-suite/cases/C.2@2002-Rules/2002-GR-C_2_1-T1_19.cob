      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_19
      *> rules: [2002-GR-C.2.1-T1.19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 19 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> C.2.1 only lists characters TR 10176 recommends for
      *> identifiers; Georgian 10A0-10C5, 10D0-10F6 is a recommendation,
      *> not a repertoire every compiler must accept; what the text
      *> leaves to the implementor, which this test does not show: C.2.1
      *> lists characters 'recommended for use in programming language
      *> identifiers'. Which extended letters a compiler's character set
      *> accepts in user-defined words, and how they are encoded and
      *> counted in columns 8-72, is the implementor's; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GEOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X-AB        PIC 9(3) VALUE 5.
       01  Y-ABC       PIC X(5) VALUE "HELLO".
       01  Z-ABC       PIC 9(3) VALUE 0.
       01  E-OUT       PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 10 TO X-AB.
           MOVE X-AB TO E-OUT.
           DISPLAY E-OUT.
           DISPLAY Y-ABC.
           COMPUTE Z-ABC = X-AB * 2.
           MOVE Z-ABC TO E-OUT.
           DISPLAY E-OUT.
           STOP RUN.
