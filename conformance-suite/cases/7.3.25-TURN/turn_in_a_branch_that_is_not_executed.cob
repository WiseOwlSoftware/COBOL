      *>--- conformance-case
      *> id: turn_in_a_branch_that_is_not_executed
      *> rules: [GR-7.3.25.4-5, 2014-GR-7.3.20.3-4, GR-7.3.4-5,
      *>    2014-GR-7.3.3-4, 2002-GR-7.2.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.4 GR5 (§2014:7.3.20.3 GR4): "That TURN directive
      *> applies to any succeeding statement in the sequence of source
      *> lines, whether or not that succeeding statement is within the
      *> scope of the statement in which the TURN directive is
      *> specified." The directive stands in the branch of an IF
      *> statement that is not executed; the STRING statement comes
      *> after it in the source lines, so its overflow is checked.
      *> Fails if the directive takes effect only when control reaches
      *> it: the status is then spaces.
      *> §2023:7.3.4 GR5 (§2014:7.3.3 GR4, §2002:7.2.3 GR4) says it of
      *> every directive: it "is independent of execution flow".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNSKIP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 W PIC X(4) VALUE SPACES.
       01 S PIC X(18) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
       >>TURN EC-OVERFLOW-STRING CHECKING OFF
           IF N = 1
       >>TURN EC-OVERFLOW-STRING CHECKING ON
               DISPLAY "NOT RUN"
           END-IF
           STRING "ABCDEFGH" DELIMITED BY SIZE INTO W
           MOVE FUNCTION EXCEPTION-STATUS TO S
           DISPLAY "[" S "]"
           STOP RUN.
