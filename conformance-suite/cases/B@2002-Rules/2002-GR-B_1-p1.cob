      *>--- conformance-case
      *> id: 2002-GR-B_1-p1
      *> rules: [2002-GR-B.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.1 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> the review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test IMPLEMENTOR: B.1 p1: "a list of the
      *> language elements ... that depend on implementor definition to
      *> complete the specification"; the program shows none of it, and
      *> DISPLAY B is not portable; what the text leaves to the
      *> implementor, which this test does not show: B.1 p1 only says
      *> that the listed elements are completed by the implementor. Here
      *> the device form of DISPLAY of an unedited numeric item B is the
      *> implementor's (ISO 14.9.11.4 GR 1), so the line '124' is not
      *> fixed by the 2002 text; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPLDEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 123.
       01 B PIC 9(3) VALUE 0.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD 1 TO A GIVING B
           MOVE B TO E
           DISPLAY E
           DISPLAY "DONE"
           STOP RUN.
