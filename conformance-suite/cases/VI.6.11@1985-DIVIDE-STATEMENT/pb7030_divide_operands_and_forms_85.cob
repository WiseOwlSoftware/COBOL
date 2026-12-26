      *>--- conformance-case
      *> id: pb7030_divide_operands_and_forms_85
      *> rules: [1985-SR-VI.6.11.3-1, 1985-SR-VI.6.11.3-2,
      *>     1985-SR-VI.6.11.3-3, 1985-FMT-VI.6.11.2,
      *>    2002-FMT-14.8.11.1, 2014-FMT-14.9.11.1, FMT-14.9.12.2,
      *>    GR-14.7.5-p2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.11.3 SR1 - each identifier is an elementary numeric
      *> item, except that one after GIVING or REMAINDER may be an
      *> elementary numeric edited item. SR2 - each literal is a numeric
      *> literal. L1: DIVIDE 9 BY 2 GIVING CE REMAINDER RE stores 4 in
      *> the edited CE ("  4") and the remainder 1 in the edited RE
      *> (" 1"). SR3 - the composite of operands is at most 18 digits.
      *> L2: DIVIDE 3 INTO X18, an 18 digit item, gives
      *> 333333333333333333.
      *> §1985:VI.6.11.2 (§2002:14.8.11.1, §2014:14.9.11.1,
      *> §2023:14.9.12.2) - in each of the five formats the word ON of
      *> ON SIZE ERROR and NOT ON SIZE ERROR is optional. A division by
      *> zero is a size error (§1985:VI.6.4.2) that leaves the receivers
      *> as they were. Each format, with Z zero: statement A divides by
      *> Z with ON, B without ON (both SIZE ERROR); C and D divide by
      *> D (2) with and without ON (both OK). S starts at 8.
      *> Format 1 (INTO): S 8 -> 4 -> 2 (F1C, F1D). Format 2 (INTO
      *> GIVING): C 1 (S 2 / 2). Format 3 (BY GIVING): C 1 (S 2 / 2).
      *> Formats 4 and 5 (GIVING REMAINDER) after S is set to 7: C 3 and
      *> R 1 each time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CE PIC ZZ9.
       01  RE PIC Z9.
       01  X18 PIC 9(18) VALUE 999999999999999999.
       01  XA PIC X(18).
       01  S PIC 9 VALUE 8.
       01  D PIC 9 VALUE 2.
       01  Z PIC 9 VALUE 0.
       01  C PIC 9 VALUE 0.
       01  R PIC 9 VALUE 0.
       01  SA PIC X.
       01  CA PIC X.
       01  RA PIC X.
       PROCEDURE DIVISION.
       P1.
           DIVIDE 9 BY 2 GIVING CE REMAINDER RE.
           DISPLAY "L1 " CE " " RE.
           DIVIDE 3 INTO X18.
           MOVE X18 TO XA
           DISPLAY "L2 " XA.
           DIVIDE Z INTO S
               ON SIZE ERROR DISPLAY "F1A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F1A OK"
           END-DIVIDE.
           DIVIDE Z INTO S
               SIZE ERROR DISPLAY "F1B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F1B OK"
           END-DIVIDE.
           DIVIDE D INTO S
               ON SIZE ERROR DISPLAY "F1C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F1C OK"
           END-DIVIDE.
           DIVIDE D INTO S
               SIZE ERROR DISPLAY "F1D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F1D OK"
           END-DIVIDE.
           MOVE S TO SA
           DISPLAY "S " SA.
           DIVIDE Z INTO S GIVING C
               ON SIZE ERROR DISPLAY "F2A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F2A OK"
           END-DIVIDE.
           DIVIDE Z INTO S GIVING C
               SIZE ERROR DISPLAY "F2B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F2B OK"
           END-DIVIDE.
           MOVE C TO CA
           DISPLAY "C " CA.
           DIVIDE D INTO S GIVING C
               ON SIZE ERROR DISPLAY "F2C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F2C OK"
           END-DIVIDE.
           DIVIDE D INTO S GIVING C
               SIZE ERROR DISPLAY "F2D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F2D OK"
           END-DIVIDE.
           MOVE C TO CA
           DISPLAY "C " CA.
           MOVE 0 TO C.
           DIVIDE S BY Z GIVING C
               ON SIZE ERROR DISPLAY "F3A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F3A OK"
           END-DIVIDE.
           DIVIDE S BY Z GIVING C
               SIZE ERROR DISPLAY "F3B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F3B OK"
           END-DIVIDE.
           MOVE C TO CA
           DISPLAY "C " CA.
           DIVIDE S BY D GIVING C
               ON SIZE ERROR DISPLAY "F3C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F3C OK"
           END-DIVIDE.
           DIVIDE S BY D GIVING C
               SIZE ERROR DISPLAY "F3D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F3D OK"
           END-DIVIDE.
           MOVE C TO CA
           DISPLAY "C " CA.
           MOVE 7 TO S.
           MOVE 0 TO C.
           DIVIDE Z INTO S GIVING C REMAINDER R
               ON SIZE ERROR DISPLAY "F4A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F4A OK"
           END-DIVIDE.
           DIVIDE Z INTO S GIVING C REMAINDER R
               SIZE ERROR DISPLAY "F4B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F4B OK"
           END-DIVIDE.
           MOVE C TO CA
           MOVE R TO RA
           DISPLAY "C " CA " R " RA.
           DIVIDE D INTO S GIVING C REMAINDER R
               ON SIZE ERROR DISPLAY "F4C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F4C OK"
           END-DIVIDE.
           MOVE C TO CA
           MOVE R TO RA
           DISPLAY "C " CA " R " RA.
           MOVE 0 TO C R.
           DIVIDE D INTO S GIVING C REMAINDER R
               SIZE ERROR DISPLAY "F4D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F4D OK"
           END-DIVIDE.
           MOVE C TO CA
           MOVE R TO RA
           DISPLAY "C " CA " R " RA.
           MOVE 0 TO C R.
           DIVIDE S BY Z GIVING C REMAINDER R
               ON SIZE ERROR DISPLAY "F5A SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F5A OK"
           END-DIVIDE.
           DIVIDE S BY Z GIVING C REMAINDER R
               SIZE ERROR DISPLAY "F5B SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F5B OK"
           END-DIVIDE.
           MOVE C TO CA
           MOVE R TO RA
           DISPLAY "C " CA " R " RA.
           DIVIDE S BY D GIVING C REMAINDER R
               ON SIZE ERROR DISPLAY "F5C SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F5C OK"
           END-DIVIDE.
           MOVE C TO CA
           MOVE R TO RA
           DISPLAY "C " CA " R " RA.
           MOVE 0 TO C R.
           DIVIDE S BY D GIVING C REMAINDER R
               SIZE ERROR DISPLAY "F5D SIZE ERROR"
               NOT SIZE ERROR DISPLAY "F5D OK"
           END-DIVIDE.
           MOVE C TO CA
           MOVE R TO RA
           DISPLAY "C " CA " R " RA.
           STOP RUN.
