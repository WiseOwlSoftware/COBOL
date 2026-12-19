      *>--- conformance-case
      *> id: SR-14_9_12_3-1
      *> rules: [SR-14.9.12.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.12.3 SR1 (DIVIDE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-DIVISOR   PIC 9(3) VALUE 4.
       01 B-DIVIDEND  PIC 9(3) VALUE 100.
       01 C-QUOTIENT  PIC 9(3) VALUE 0.
       01 R-REMAIN    PIC 9(3) VALUE 0.
       01  B-DIVIDEND-E PIC ZZ9.
       01  C-QUOTIENT-E PIC ZZ9.
       01  R-REMAIN-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DIVIDE A-DIVISOR INTO B-DIVIDEND.
           MOVE B-DIVIDEND TO B-DIVIDEND-E
           DISPLAY B-DIVIDEND-E.
           DIVIDE B-DIVIDEND BY A-DIVISOR GIVING C-QUOTIENT
               REMAINDER R-REMAIN.
           MOVE C-QUOTIENT TO C-QUOTIENT-E
           DISPLAY C-QUOTIENT-E.
           MOVE R-REMAIN TO R-REMAIN-E
           DISPLAY R-REMAIN-E.
           STOP RUN.
