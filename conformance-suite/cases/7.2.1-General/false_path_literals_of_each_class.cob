      *>--- conformance-case
      *> id: false_path_literals_of_each_class
      *> rules: [2014-SR-7.2-p2, SR-7.2.1-p2, 2002-SR-7.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:7.2 (§2002:7.1, §2023:7.2.1): "The following elements and
      *> the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", among them "alphanumeric, boolean, and national literals"
      *> and "fixed and floating indicators". The false path of the IF
      *> directive holds a boolean and a national literal and one that a
      *> floating literal continuation indicator continues, each correct.
      *> The control of false-path-boolean-literal-with-a-two,
      *> false-path-national-literal-not-closed and
      *> false-path-continuation-with-the-other-symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPLITC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B4 PIC 1(4).
       01  N4 PIC N(4).
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 2
           MOVE B"1011" TO B4
<<         MOVE N"OPEN" TO N4
           DISPLAY "AB"-
               "CD".
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
