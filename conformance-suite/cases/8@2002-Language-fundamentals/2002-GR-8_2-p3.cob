      *>--- conformance-case
      *> id: 2002-GR-8_2-p3
      *> rules: [2002-GR-8.2-p3]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p3 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 8.2 p3: locale values, formats or algorithms are
      *> determined at runtime. 8.10 lists the context-sensitive word
      *> LC_ALL (underscore); LC-ALL is not a 2002 word; what the text
      *> leaves to the implementor, which this test does not show: 8.2
      *> p6: "The implementor shall specify the manner in which the user
      *> default locale is defined". What the runtime locale holds is
      *> the implementor's, so only acceptance of SET LOCALE is
      *> portable; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 123.
       01 M PIC 9(3) VALUE 0.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO USER-DEFAULT
           ADD 100 TO N GIVING M
           MOVE M TO E
           DISPLAY E
           DISPLAY "DONE"
           STOP RUN.
