      *>--- conformance-case
      *> id: same_type_equal_clauses_control
      *> rules: [2002-GR-8.5.3-p6, 2014-GR-8.5.3-p6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2014-GR-8_5_3-p6 and its siblings.
      *> §2002:8.5.3 and §2014:8.5.3: two type declarations are
      *> equivalent when they have the same type-name and each
      *> elementary item of one has a corresponding item in the other
      *> at the same position with the same length, and "Each pair of
      *> corresponding elementary items shall have the same BLANK
      *> WHEN ZERO, JUSTIFIED, PICTURE, SIGN, SYNCHRONIZED, and USAGE
      *> clauses". The two declarations of T are the same clause for
      *> clause, so the argument X and the formal parameter P are of
      *> the same type and the CALL conforms.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQCTL.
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
           CALL "EQCTLS" AS NESTED USING X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQCTLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 A PIC X(3).
          05 B PIC X(3) JUSTIFIED.
          05 C PIC 9(2) BLANK WHEN ZERO.
          05 D PIC S9(3) SIGN LEADING.
          05 E PIC 9(2) USAGE DISPLAY.
       LINKAGE SECTION.
       01 P TYPE T.
       PROCEDURE DIVISION USING P.
       S-P.
           DISPLAY A OF P.
           GOBACK.
       END PROGRAM EQCTLS.
       END PROGRAM EQCTL.
