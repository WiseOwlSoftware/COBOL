      *>--- conformance-case
      *> id: suite14-group-formal-pointer-by-content
      *> rules: [SR-14.8.2.2-2, 2014-SR-14.8.1.1-2, 2002-SR-14.7.1.1-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_group_formal_by_content
      *> source-format: fixed
      *>---
      *> §2014:14.8.1.1 SR2: "the conformance rules are the same as for
      *> a MOVE statement with the argument as the sending operand and
      *> the corresponding formal parameter as the receiving operand"
      *> A data-pointer is no operand of a MOVE statement, so it does
      *> not conform to a group formal parameter by content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WBV10YM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "WBV10YMN" AS NESTED USING BY CONTENT PT
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WBV10YMN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC X(8).
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY L "."
           GOBACK.
       END PROGRAM WBV10YMN.
       END PROGRAM WBV10YM.
