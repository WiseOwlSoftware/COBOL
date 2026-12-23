      *>--- conformance-case
      *> id: 2014-RV-15_44-p2
      *> rules: [2014-RV-15.44-p2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.44 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r36 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-RV-15.44-p2: the function is integer, so FACTORIAL
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOFDFAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X(8) VALUE "16010105".
       01 N PIC 9(6).
       01 E PIC Z(5)9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = FUNCTION FACTORIAL(
            FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD"
            D))
           MOVE N TO E
           DISPLAY "[" E "]"
           STOP RUN.
