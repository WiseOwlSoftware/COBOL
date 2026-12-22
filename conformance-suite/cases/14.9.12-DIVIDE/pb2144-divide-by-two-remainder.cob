      *>--- conformance-case
      *> id: pb2144-divide-by-two-remainder
      *> rules: [FMT-14.9.12.2, 2014-FMT-14.9.11.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> DIVIDE Format 5 prints ONE `BY {identifier-1 | literal-1}`; two BY operands are a format
      *> violation. Before the fix this was a parse error (COBOL2269).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A BY B 3 GIVING D REMAINDER E
           STOP RUN.
