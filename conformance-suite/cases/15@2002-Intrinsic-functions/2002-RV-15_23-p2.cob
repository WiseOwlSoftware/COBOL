      *>--- conformance-case
      *> id: 2002-RV-15_23-p2
      *> rules: [2002-RV-15.23-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: GnuCOBOL's syntax error on 'FUNCTION EXCEPTION-
      *> STATEMENT (1:1)' is itself contrary to §2002:8.4.2.3.2 SR2, but
      *> the expected output is not portable: with no LOCATION phrase,
      *> EXCEPTION-STATEMENT returns 31 spaces only if 'the implementor
      *> does not save the location information' (§2002:15.27.2 RV1),
      *> which the implementor specifies (7.2.19.3 GR5); 15.27.2 gives
      *> no value for the other choice. Withdraw (the ref-mod
      *> nonconformance is witnessed by 2002-GR-14_5_12_1_5-T14_33).
      *> §2002:15.23 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(31) VALUE ALL "Z".
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-STATEMENT TO WS-TEXT
           IF WS-TEXT = SPACES
               DISPLAY "MOVED SPACES"
           ELSE
               DISPLAY "NOT SPACES"
           END-IF
           IF FUNCTION EXCEPTION-STATEMENT (1:1) = SPACE
               DISPLAY "REFMOD OK"
           ELSE
               DISPLAY "REFMOD BAD"
           END-IF
           IF FUNCTION EXCEPTION-LOCATION (1:1) = SPACE
               DISPLAY "LOCATION OK"
           ELSE
               DISPLAY "LOCATION BAD"
           END-IF
           STOP RUN.
