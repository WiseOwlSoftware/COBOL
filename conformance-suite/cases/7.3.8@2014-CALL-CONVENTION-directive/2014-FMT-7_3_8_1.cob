      *>--- conformance-case
      *> id: 2014-FMT-7_3_8_1
      *> rules: [FMT-7.3.9.2, 2014-FMT-7.3.8.1, 2002-FMT-7.2.8.1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-FMT-7_3_8_1-control
      *> source-format: fixed
      *>---
      *> §2014:7.3.8.1 (§2002:7.2.8.1, §2023:7.3.9.2): the operand of
      *> the directive stands in braces, so one of COBOL and
      *> call-convention-name-1 is written. The marked directive has
      *> neither. Fails if the operand is taken as optional, with COBOL
      *> as its default.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCBARE.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<     >>CALL-CONVENTION
           DISPLAY "OK"
           STOP RUN.
