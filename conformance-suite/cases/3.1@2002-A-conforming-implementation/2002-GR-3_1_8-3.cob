      *>--- conformance-case
      *> id: 2002-GR-3_1_8-3
      *> rules: [2002-GR-3.1.8-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:3.1.8 GR3 (A conforming implementation). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: different functionality ... provided that
      *> standard-conforming behavior is also implemented and that an
      *> implementor-defined mechanism exists for selection of the
      *> nonstandard behavior; what the text leaves to the implementor,
      *> which this test does not show: "an implementor-defined
      *> mechanism exists for selection of the nonstandard behavior" and
      *> "a warning mechanism that optionally can be invoked": the
      *> selection and warning mechanisms are the implementor's. A
      *> program shows only standard behavior when no mechanism is
      *> invoked; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N3 PIC 999.
       01 E3 PIC ZZ9.
       01 S3 PIC X(3).
       01 N5 PIC 9(5) VALUE 12345.
       PROCEDURE DIVISION.
           MOVE N5 TO N3
           MOVE N3 TO E3
           DISPLAY E3
           MOVE "ABCDE" TO S3
           DISPLAY S3
           ADD 1 TO N3
           MOVE N3 TO E3
           DISPLAY E3
           STOP RUN.
