      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_21
      *> rules: [2002-GR-C.2.1-T1.21, 2014-GR-B.3.1-T1.52]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: whether the Katakana are extended letters
      *> depends on the implementor-defined compile-time coded
      *> character set (§2002:8.1.2.1 GR4a), so whether these
      *> data-names are accepted is the implementor's; the rule is
      *> about those characters, so no rewrite keeps it.
      *> §2002:C.2.1 Table 1 row 21 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> C.2.1: Katakana 30A1-30F6, 30FB-30FC are 'recommended for use
      *> in programming language identifiers'; データ and カウント use only
      *> these code points; what the text leaves to the implementor,
      *> which this test does not show: C.2.1 only lists characters
      *> 'recommended for use in programming language identifiers'. It
      *> is a recommendation, not a requirement, so whether a compiler
      *> accepts Katakana in user-defined words is left open. Also
      *> DISPLAY of unedited カウント breaks suite portability; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KATA1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 データ PIC 9(3) VALUE 12.
       01 カウント PIC 9(3) VALUE 30.
       PROCEDURE DIVISION.
           ADD データ TO カウント.
           IF カウント = 42
               DISPLAY "KATAKANA NAMES OK"
           ELSE
               DISPLAY "KATAKANA NAMES WRONG"
           END-IF.
           STOP RUN.
