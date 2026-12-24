      *>--- conformance-case
      *> id: 2014-GR-3_2_9-3
      *> rules: [2014-GR-3.2.9-3]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:3.2.9 GR3: an implementation that gives a standard
      *> element another behavior shall also have the standard one. The
      *> program uses none but standard elements, and its output is the
      *> standard one: MOVE to a numeric item cuts the high-order
      *> digits, MOVE to an alphanumeric item the characters on the
      *> right.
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
