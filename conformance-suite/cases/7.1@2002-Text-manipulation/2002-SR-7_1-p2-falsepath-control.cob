      *>--- conformance-case
      *> id: 2002-SR-7_1-p2-falsepath-control
      *> rules: [2002-SR-7.1-p2, 2014-GR-7.2-p6, 2014-SR-7.2-p4,
      *>    2014-SR-7.2-p2]
      *> accept: [2002, 2014]
      *> files: [FPLIB.cpy]
      *> source-format: fixed
      *>---
      *> The control of the 2002-SR-7_1-p2-falsepath flagged tests: the
      *> false path holds a closed literal, a COPY statement in its
      *> general format and a constant entry whose FROM phrase names a
      *> compilation variable, each syntactically correct (§2002:7.1:
      *> "The following elements ... shall be syntactically correct in
      *> the initial source text and library text"). The false path's
      *> lines may be omitted from the expanded compilation group
      *> (§2002:7.1 step 1), so FPLIB, which would declare a second
      *> W-OPEN, is never incorporated. It displays CLOSED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TMFPCTL.
       >>DEFINE X AS 1
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>IF X = 2
       COPY FPLIB.
       01 C-NUM CONSTANT FROM X.
       01 W-OPEN PIC X(4) VALUE "OPEN".
       >>END-IF
       PROCEDURE DIVISION.
           DISPLAY "CLOSED"
           STOP RUN.
