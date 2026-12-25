      *>--- conformance-case
      *> id: display-of-a-numeric-edited-item-of-usage-display
      *> rules: [GR-8.5.2.1-T2.6, 2014-GR-8.5.2-T3.5,
      *>    2002-GR-8.5.2-T3.5, AR-15.26.3-1, 2014-AR-15.23.2-1,
      *>    2002-AR-15.21.2-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The class of the
      *>    argument is in its data description entry"}
      *> control: display-of-a-numeric-edited-item-of-usage-display-ok
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.1 Table 2 (§2014:8.5.2 Table 3, §2002:8.5.2 Table 3):
      *> of class national is "Numeric-edited (if usage is national)".
      *> E is numeric-edited of usage display, so it is not, and it is no
      *> argument of DISPLAY-OF: "Argument-1 shall be of class national"
      *> (§2023:15.26.3 AR1, §2014:15.23.2 AR1, §2002:15.21.2 AR1). In the
      *> control E is of usage national.
      *> Fails if every numeric-edited item is taken for national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEDISP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZ9.
       01  R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO E
<<           MOVE FUNCTION DISPLAY-OF (E) TO R
           DISPLAY "OK"
           STOP RUN.
