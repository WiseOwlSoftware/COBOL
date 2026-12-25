      *>--- conformance-case
      *> id: false-path-boolean-literal-with-a-two
      *> rules: [2014-SR-7.2-p2, SR-7.2.1-p2, 2002-SR-7.1-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: false_path_literals_of_each_class
      *> source-format: fixed
      *>---
      *> §2014:7.2 (§2002:7.1, §2023:7.2.1): "The following elements and
      *> the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", among them "boolean ... literals". "Boolean-character-1
      *> shall be a boolean character, '0' or '1'" (§2023:8.3.3.4.3 SR2;
      *> §2014:8.3.1.2.3.2 SR2; §2002:8.3.1.2.3.2 SR2). The marked line,
      *> in the false path, writes 2 in one.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPLITB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B4 PIC 1(4).
       01  N4 PIC N(4).
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 2
<<         MOVE B"1012" TO B4
           MOVE N"OPEN" TO N4
           DISPLAY "AB"-
               "CD".
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
