      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_4
      *> rules: [2014-GR-14.6.12.1.5-T14.4, 2014-GR-14.6.12.1.5-T14.6, 2014-GR-14.6.12.1.5-T14.16, 2014-GR-14.6.12.1.5-T14.24]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 4; §2014:14.6.12.1.5 Table 14
      *> row 6; §2014:14.6.12.1.5 Table 14 row 16; §2014:14.6.12.1.5
      *> Table 14 row 24 (Exception conditions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r31 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Table 14 rows 4, 6, 16 and 24: each -IMP name is accepted in
      *> TURN, USE and RAISE and names its own condition.
       >>TURN EC-ARGUMENT-IMP EC-BOUND-IMP CHECKING ON
       >>TURN EC-DATA-IMP EC-FLOW-IMP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GIMP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-ARGUMENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-IMP.
       P-ARGUMENT.
           DISPLAY "DECL ARGUMENT " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       D-BOUND SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-IMP.
       P-BOUND.
           DISPLAY "DECL BOUND " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       D-DATA SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-IMP.
       P-DATA.
           DISPLAY "DECL DATA " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       D-FLOW SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-IMP.
       P-FLOW.
           DISPLAY "DECL FLOW " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           RAISE EXCEPTION EC-ARGUMENT-IMP
           RAISE EXCEPTION EC-BOUND-IMP
           RAISE EXCEPTION EC-DATA-IMP
           RAISE EXCEPTION EC-FLOW-IMP
           DISPLAY "DONE"
           STOP RUN.
