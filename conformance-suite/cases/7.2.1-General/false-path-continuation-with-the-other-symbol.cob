      *>--- conformance-case
      *> id: false-path-continuation-with-the-other-symbol
      *> rules: [2014-SR-7.2-p2, SR-7.2.1-p2, 2002-SR-7.1-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: false_path_literals_of_each_class
      *> source-format: fixed
      *>---
      *> §2014:7.2 (§2002:7.1, §2023:7.2.1): "The following elements and
      *> the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", among them "floating indicators". After a floating
      *> literal continuation indicator "the first nonblank character of
      *> each continuation line shall be the quotation symbol used in the
      *> opening delimiter of the literal" (§2014:6.2.2.1 SR6;
      *> §2002:6.1.2.1 SR6; §2023:6.2.3.2 SR6). The marked line, in the
      *> false path, has the other symbol.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPLITF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B4 PIC 1(4).
       01  N4 PIC N(4).
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 1 = 2
           MOVE B"1011" TO B4
           MOVE N"OPEN" TO N4
           DISPLAY "AB"-
<<             'CD'.
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
