      *>--- conformance-case
      *> id: 2002-SR-14_3-p1
      *> rules: [2002-SR-14.3-p1, 2014-GR-14.4.1-p1, 2014-SR-14.4-p1,
      *>    SR-14.4.1-p1, 2002-FMT-8.4.1.1.1, FMT-8.4.2.2.2,
      *>    2002-GR-14.3.1-p1, GR-14.4.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.3 p1 (Procedure division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROCTEST.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       START-PARA.
           PERFORM WORK-PARA OF SEC-A
           PERFORM WORK-PARA IN SEC-B
           PERFORM SEC-A
           PERFORM SEC-A THRU SEC-B
           STOP RUN.
       SEC-A SECTION.
       WORK-PARA.
           DISPLAY "A-WORK".
       SEC-B SECTION.
       WORK-PARA.
           DISPLAY "B-WORK".
