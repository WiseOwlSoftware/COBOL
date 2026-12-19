      *>--- conformance-case
      *> id: 2002-SR-C-p1
      *> rules: [2002-SR-C-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C p1 (?). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test IMPLEMENTOR: The repertoire
      *> includes the basic letters, basic digits, and basic hyphen and
      *> underscore; the remaining characters ... are referred to as
      *> extended letters; what the text leaves to the implementor,
      *> which this test does not show: "use of extended letters in
      *> user-defined words can impact source code portability because
      *> the full set of extended letters is not widely implemented":
      *> which extended letters (É) a compiler supports is open; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ANNEXC.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 CAFE_NAME-9  PIC X(5) VALUE "ALPHA".
000600 PROCEDURE DIVISION.
000700     DISPLAY CAFE_NAME-9
000800     STOP RUN.
