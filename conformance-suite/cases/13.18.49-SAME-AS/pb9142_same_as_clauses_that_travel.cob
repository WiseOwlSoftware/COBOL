*>--- conformance-case
*> id: pb9142_same_as_clauses_that_travel
*> rules: [GR-13.18.49.4-1, GR-13.18.49.4-3, 2014-GR-13.18.49.3-1, 2014-GR-13.18.49.3-3,
*>    SR-13.18.1.3-1, 2014-SR-13.18.1.2-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> ISO 13.18.49.4 (2002: 13.16.47.3, 2014: 13.18.49.3) GR1 codes the
      *> description of data-name-1 at the subject, and GR3 the USAGE clause
      *> of an alphanumeric group above it.
      *> DERIVATION:
      *>  E is a bit item by the USAGE BIT clause of the alphanumeric group
      *>  G; GR3 gives S that clause, so its ALIGNED clause conforms and S
      *>  is four boolean positions -> S=[1010] LEN 4.
      *>  N is SAME AS K, K is TYPE T, and T holds A SAME AS M, whose member
      *>  is TYPE U: a chain with no circle -> 5 + 3 digits, N LEN 8 and
      *>  N=[00042007].
      *>  EN is national by the GROUP-USAGE clause of GN, which GR4 gives to a
      *>  group subject only: SN is PIC S9(3) SIGN LEADING SEPARATE
      *>  -> SN=[-005].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9142C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE BIT.
          05 E PIC 1(4) ALIGNED.
       01 S SAME AS E.
       01 N SAME AS K.
       01 K TYPE T.
       01 T TYPEDEF.
          05 A SAME AS M.
          05 B PIC 9(3).
       01 M.
          05 M1 TYPE U.
       01 U TYPEDEF PIC 9(5).
       01 GN GROUP-USAGE NATIONAL.
          05 EN PIC S9(3) SIGN LEADING SEPARATE.
       01 SN SAME AS EN.
       01 L PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"1010" TO S
           MOVE FUNCTION LENGTH(S) TO L
           DISPLAY "S=[" S "] LEN " L
           MOVE 42 TO M1 OF N
           MOVE 7 TO B OF N
           MOVE FUNCTION LENGTH(N) TO L
           DISPLAY "N=[" N "] LEN " L
           MOVE -5 TO SN
           DISPLAY "SN=[" SN "]"
           STOP RUN.
