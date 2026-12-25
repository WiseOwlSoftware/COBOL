      *>--- conformance-case
      *> id: 1985-GR-VI_4_5_4-11-no-clause-85
      *> rules: [1985-GR-VI.4.5.4-11]
      *> flag: {kind: syntax, at: [85], why: "the paragraph and the
      *>    picture are in the text"}
      *> control: 1985-GR-VI_4_5_4-11-no-clause-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR11: "If this clause is not present, only the
      *> currency sign defined in the COBOL character set may be used as
      *> the currency symbol in the PICTURE clause." There is no
      *> CURRENCY SIGN clause, and the marked picture has # as its
      *> currency symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11NOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 12.
<<     01  E PIC ##9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N TO E.
           DISPLAY "E" E.
           STOP RUN.
