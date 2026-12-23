      *>--- conformance-case
      *> id: pb8235_unselected_directives_of_2023
      *> rules: [SR-7.2.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Each directive that 2023 introduces is a compiler directive
      *> there (§2023:8.12), so a correctly written one is accepted
      *> in the false path of an IF directive and does nothing: the
      *> DISPLAY statement after it is all the program does. The same
      *> PUSH is refused below 2023
      *> (pb8235-unselected-push-below-2023).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8235C2.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>PUSH ALL
       >>POP ALL
       >>DISPLAY "UNSELECTED"
       >>COBOL-WORDS UNDEFINE "SUBTRACT"
       >>FLAG-14 ALL ON
       >>REF-MOD-ZERO-LENGTH ON
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
