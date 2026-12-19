      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_11
      *> rules: [2002-GR-C.2.1-T1.11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 11 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> C.2.1: "characters identified in Annex A of TR 10176:2001 as
      *> recommended for use in programming language identifiers";
      *> Oriya: 0B05-0B0C ... 0B2A-0B30; what the text leaves to the
      *> implementor, which this test does not show: Annex C only lists
      *> characters 'recommended' for identifiers; no rule makes any
      *> compiler accept Oriya letters (U+0B15, U+0B16, U+0B30) as
      *> extended letters in user-defined words. The repertoire and
      *> source encoding are left to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORIYA1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-KA PIC X(3) VALUE "ONE".
       01 X-KHA PIC X(3) VALUE "TWO".
       01 X-RA PIC X(5) VALUE "THREE".
       PROCEDURE DIVISION.
           DISPLAY X-KA.
           DISPLAY X-KHA.
           DISPLAY X-RA.
           STOP RUN.
