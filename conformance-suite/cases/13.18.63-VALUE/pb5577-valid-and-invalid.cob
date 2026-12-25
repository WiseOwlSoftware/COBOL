      *>--- conformance-case
      *> id: pb5577-valid-and-invalid
      *> rules: [SR-13.18.63.3-37, 2014-SR-13.18.63.2-30,
      *>    2002-SR-13.16.61.2-27]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the VALID entry and the INVALID entry of QTY, which the rule does not allow together"}
      *> control: pb5577-valid-and-invalid-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR37: "The VALID phrase and the INVALID phrase
      *> shall not both be specified for the same conditional variable."
      *> (§2002:13.16.61.2 SR27 and §2014:13.18.63.2 SR30 say the same.)
      *> QTY has one content-validation entry with VALID and one with
      *> INVALID.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577VI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
<<           88 VALUES 1 THRU 50 VALID.
<<           88 VALUE 13 INVALID.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
