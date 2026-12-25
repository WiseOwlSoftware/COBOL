      *>--- conformance-case
      *> id: 2014-GR-8_5_3-p6-6
      *> rules: [2014-GR-8.5.3-p6, 2002-GR-8.5.3-p6]
      *> flag: {kind: syntax, at: [2002, 2014], why: "The CALL
      *>    violates its syntax rule on conformance of parameters:
      *>    argument and formal parameter shall be of the same type"}
      *> control: same_type_equal_clauses_control
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2002:8.5.3 and §2014:8.5.3, equivalent type declarations:
      *> "Each pair of corresponding elementary items shall have the
      *> same BLANK WHEN ZERO, JUSTIFIED, PICTURE, SIGN,
      *> SYNCHRONIZED, and USAGE clauses". The two declarations of T
      *> differ in the USAGE clause of one item only, and E is the
      *> last item, so no position differs. So X and P are not of the
      *> same type, and §2002:14.7.1.1 (§2014:14.8.1.1) asks: "If
      *> either the formal parameter or the corresponding argument is
      *> a strongly-typed group item, both shall be of the same
      *> type." The CALL statement applies that rule (§2002:14.8.4.2
      *> SR22, §2014:14.9.4.2 SR25).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 A PIC X(3).
          05 B PIC X(3) JUSTIFIED.
          05 C PIC 9(2) BLANK WHEN ZERO.
          05 D PIC S9(3) SIGN LEADING.
          05 E PIC 9(2) USAGE DISPLAY.
       01 X TYPE T.
       PROCEDURE DIVISION.
       M-P.
           MOVE "ABC" TO A OF X.
<<         CALL "EQUSES" AS NESTED USING X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQUSES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 A PIC X(3).
          05 B PIC X(3) JUSTIFIED.
          05 C PIC 9(2) BLANK WHEN ZERO.
          05 D PIC S9(3) SIGN LEADING.
          05 E PIC 9(2) USAGE PACKED-DECIMAL.
       LINKAGE SECTION.
       01 P TYPE T.
       PROCEDURE DIVISION USING P.
       S-P.
           DISPLAY A OF P.
           GOBACK.
       END PROGRAM EQUSES.
       END PROGRAM EQUSE.
