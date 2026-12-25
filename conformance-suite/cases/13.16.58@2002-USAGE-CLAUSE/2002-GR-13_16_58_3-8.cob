      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-8
      *> rules: [2002-GR-13.16.58.3-8, 2014-GR-13.18.60.3-8,
      *>    SR-13.18.60.3-13,
      *>    2014-SR-13.18.60.2-13,
      *>    2002-SR-13.16.58.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> I3: usage national "explicitly or implicitly"; it has no USAGE
      *> clause and is stored as N3 is.
      *> §2002:13.16.58.3 GR8 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N USAGE NATIONAL VALUE N"A".
       01 N3 PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01 I3 PIC N(3) VALUE N"ABC".
       01 X1 PIC X VALUE "A".
       01 BN1 PIC 9(4).
       01 BN3 PIC 9(4).
       01 BX1 PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE BN1 = FUNCTION BYTE-LENGTH(N1)
           COMPUTE BN3 = FUNCTION BYTE-LENGTH(N3)
           COMPUTE BX1 = FUNCTION BYTE-LENGTH(X1)
           IF BN3 = 3 * BN1
               DISPLAY "UNIFORM"
           ELSE
               DISPLAY "NOT UNIFORM"
           END-IF
           IF BN1 >= BX1 AND FUNCTION MOD(BN1, BX1) = 0
               DISPLAY "MULTIPLE"
           ELSE
               DISPLAY "NOT MULTIPLE"
           END-IF
           IF FUNCTION BYTE-LENGTH(I3) = BN3 AND I3 = N3
               DISPLAY "IMPLICIT"
           ELSE
               DISPLAY "NOT IMPLICIT"
           END-IF
           STOP RUN.
