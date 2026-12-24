      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_2-p1
      *> rules: [2002-SR-8.3.1.1.2-p1, SR-8.3.2.3.1-p1,
      *>    GR-8.3.2.3.4-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.2 p1: "A system-name is used to communicate with
      *> the operating environment. The implementor may define rules
      *> for the formation of a system-name that add restrictions to
      *> the rules for formation of a COBOL word." The legal side: a
      *> computer-name that is a COBOL word is accepted in the
      *> SOURCE-COMPUTER and OBJECT-COMPUTER paragraphs. The name
      *> SUITE-COMPUTER stands for one of the implementor. A compiler
      *> that refuses it fails. The test 2002-SR-8_3_1_1_2-p1-2 holds
      *> the refusal of a name that is not a COBOL word.
      *> §2023:8.3.2.3.1 p1 and §2023:8.3.2.3.4 are the same rules.
      *> Fails if the computer-name of the implementor is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNAME1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 1.
       01 WS-EDIT PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-EDIT
           DISPLAY "COMPUTER-NAME ACCEPTED"
           DISPLAY WS-EDIT
           STOP RUN.
