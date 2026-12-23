*>--- conformance-case
*> id: pb695-validate-status-no-when
*> rules: [FMT-13.18.62.2, 2014-FMT-13.16.1, 2014-FMT-13.18.62.1]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*> portable: unverified
*>---
      *> THE OMITTED OPTIONAL WORD (PB695). ISO 13.18.62.2 prints `{ VALIDATE-STATUS | VAL-STATUS } IS
      *> { identifier-1 | literal-1 } WHEN { ERROR | NO ERROR } [ ON { ... } ] FOR { identifier-2 } ...`.
      *> Measured on printed page 543 / folio 513: ERROR carries an underline rectangle (93.3% cover), NO
      *> one at 83.5% and ON one at 83.5%, while WHEN's box 312.75-343.36 and IS's box 214.50-223.27 have
      *> NO rule in their bands. 8.3.2.4.3 therefore makes `VALIDATE-STATUS IS "E" ERROR FOR W` a
      *> conforming spelling, and it binds as the clause with WHEN: W holds "AB12", invalid on format for
      *> PIC 9(4), so the ERROR phrase takes effect (13.18.62.4 GR2 a) and moves "E" to VS1 (GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB695VSNOWHEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 W PIC 9(4).
       01 VS1 PIC X(4)
          VALIDATE-STATUS IS "E" ERROR FOR W.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "AB12" TO G
           VALIDATE W
           DISPLAY "[" VS1 "]"
           STOP RUN.
