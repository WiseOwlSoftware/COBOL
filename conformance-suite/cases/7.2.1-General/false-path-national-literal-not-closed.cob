      *>--- conformance-case
      *> id: false-path-national-literal-not-closed
      *> rules: [2014-SR-7.2-p2, SR-7.2.1-p2, 2002-SR-7.1-p2]
      *> flag: {kind: syntax, at: {from: 2002}, unclosed: "the literal
      *>    has no closing quotation symbol"}
      *> control: false_path_literals_of_each_class
      *> source-format: fixed
      *>---
      *> §2014:7.2 (§2002:7.1, §2023:7.2.1): "The following elements and
      *> the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", among them "national literals". The one of the marked
      *> line, in the false path, has no closing quotation symbol.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPLITN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B4 PIC 1(4).
       01  N4 PIC N(4).
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 2
           MOVE B"1011" TO B4
<<         MOVE N"OPEN
           DISPLAY "AB"-
               "CD".
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
