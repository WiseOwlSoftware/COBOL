      *>--- conformance-case
      *> id: suite14_usage_of_the_format
      *> rules: [GR-4.2.10-3, 2014-GR-3.2.9-3, 2002-GR-3.1.8-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of suite14-usage-outside-the-format, for
      *> §2014:3.2.9 GR3: "This warning mechanism shall flag only
      *> extensions that are syntactically distinguishable." (At 2002
      *> the text requires no silence, §2002:3.1.8; the control is
      *> there what the flagged test is compared with.)
      *> USAGE DISPLAY is standard and required, so the entry is no
      *> extension: the program is accepted, and with the warning
      *> mechanism on, the entry draws no diagnostic (the flagged test
      *> is judged against that compilation). The output by itself
      *> shows nothing of the rule; the two tests show it together.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14EXTCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO X
           IF X = 1
               DISPLAY "ONE"
           ELSE
               DISPLAY "?"
           END-IF
           STOP RUN.
