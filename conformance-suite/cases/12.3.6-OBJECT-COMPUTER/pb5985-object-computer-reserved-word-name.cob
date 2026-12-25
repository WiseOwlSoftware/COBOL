      *>--- conformance-case
      *> id: pb5985-object-computer-reserved-word-name
      *> rules: [FMT-12.3.6.2, 1985-SR-VI.4.4.3-1,
      *>    1985-SR-XVI.2.2.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb3370_computer_paragraph_second_period
      *> source-format: fixed
      *>---
      *> §1985:VI.4.4.3 SR1 and §1985:XVI.2.2.3 SR1: "Computer-name is a
      *> system-name." A reserved word "must not appear in the program
      *> as user-defined words or system-names" (§1985:III.2), and
      *> GLOBAL is one in every edition (kb/Work PB5985). A compiler
      *> that takes any word there accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5985OC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     OBJECT-COMPUTER. GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
