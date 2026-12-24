      *>--- conformance-case
      *> id: suite14-inspect-all-figurative-replacement
      *> rules: [2002-SR-14.8.21.2-3, 2014-SR-14.9.21.2-3,
      *>    SR-14.9.22.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_inspect_all_figurative_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.21.2 SR3: "Literal-1, literal-2, literal-3,
      *> literal-4 shall not be a figurative constant that begins with
      *> the word ALL." The marked literal-3 is one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W81F99B6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(6) VALUE "AABZAC".
       01  T PIC X(6).
       01  N PIC 99 VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT S TALLYING N FOR ALL "A" BEFORE INITIAL "Z"
           MOVE N TO N-E
           DISPLAY N-E
           MOVE 0 TO N
           INSPECT S TALLYING N FOR ALL "A" AFTER INITIAL "Z"
           MOVE N TO N-E
           DISPLAY N-E
           MOVE S TO T
<<         INSPECT T REPLACING ALL "A" BY ALL "X"
           DISPLAY T
           MOVE S TO T
           INSPECT T CONVERTING "A" TO "Q"
           DISPLAY T
           MOVE S TO T
           INSPECT T CONVERTING "ABC" TO ALL "*"
           DISPLAY T
           STOP RUN.
