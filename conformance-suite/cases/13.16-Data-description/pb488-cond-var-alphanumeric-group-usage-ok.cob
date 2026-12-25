      *>--- conformance-case
      *> id: pb488-cond-var-alphanumeric-group-usage-ok
      *> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24, SR-13.16.3-24,
      *>    1985-GR-VI.5.3.4-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb488-cond-var-alphanumeric-group-usage:
      *> the same program with the violation removed. The USAGE clause
      *> stands, with DISPLAY: "USAGE (other than USAGE IS DISPLAY)"
      *> (§1985:VI.5.3.4 GR2c). Fails if a compiler refuses the
      *> condition-name because an item has the clause at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-GROUP-USAGE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
       88 G-COND VALUE "AB".
          05 X PIC 9(4) USAGE IS DISPLAY VALUE 1.
          05 Y PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
