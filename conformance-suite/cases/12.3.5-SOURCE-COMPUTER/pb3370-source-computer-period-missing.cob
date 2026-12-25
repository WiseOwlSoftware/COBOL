*>--- conformance-case
*> id: pb3370-source-computer-period-missing
*> rules: [FMT-12.3.5.2, SR-12.3.5.3-1, 2014-FMT-12.3.4.1,
*>    2014-SR-12.3.4.2-1, 2002-FMT-12.2.4.1, 2002-SR-12.2.4.2-1]
*> flag: {kind: syntax, at: {from: 2002}, unclosed: "the SOURCE-COMPUTER
*>    paragraph names a computer and has no second period"}
*> control: source-computer-name-with-its-period
*> source-format: free
*>---
      *> kb/Work PB3370 - §2023:12.3.5.3 SR1 (§2014:12.3.4.2 SR1): "If computer-name-1 is not specified, the second
      *> period in the general format may be omitted."  Here the name is written and its period is not. Fails if
      *> the second period is taken for optional after a computer-name too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3370SP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
*> <<
       SOURCE-COMPUTER. SUITE-COMPUTER
       OBJECT-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3370SP".
           STOP RUN.
