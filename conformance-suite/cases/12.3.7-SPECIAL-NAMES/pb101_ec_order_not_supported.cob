*>--- conformance-case
*> id: pb101_ec_order_not_supported
*> rules: [GR-12.3.7.4-17, RV-15.85.4-2, DOC-A.1-42, SR-8.10-T3.19,
*>    2014-GR-12.3.6.3-17, 2014-GR-14.6.12.1.5-T14.65, 2014-GR-A.3-19,
*>    2014-DOC-A.1-39, 2014-DOC-A.1-62, 2014-DOC-A.4.8-1,
*>    2014-FMT-12.3.6.1, 2014-RV-15.79.3-2, 2002-GR-B.3-8,
*>    GR-14.6.13.1.6-T13.90, 2002-GR-14.5.12.1.5-T14.54]
*> accept: {from: 2002}
*> requires: [A.3-25, A.3-46, A.4.9, A.4.12]
*> source-format: free
*>---
*> §2023:15.85.4 RV2 (§2014:15.79.3 RV2): "If the cultural ordering table is not available on the processor, or the
*> specified ordering level is not available, or the level number specified by argument-4 is not defined in the ordering
*> table, the EC-ORDER-NOT-SUPPORTED exception condition is set to exist." Here it is the table: what the ORDER TABLE
*> clause may name is the implementor's (§2023:12.3.7.4 GR17), so the harness gives a literal the clause accepts and of
*> which the processor has no table when the program runs. No level is written.
*> The condition is fatal (§2023:14.6.13.1.6 Table 13), so the USE procedure is executed (§2023:14.6.13.1.3) and
*> RESUME AT NEXT STATEMENT goes on after the MOVE, which is not completed: R keeps its value.
*> Fails if the name of the condition is not accepted in TURN and USE, or if the function compares by the default table
*> when the named one is missing.
       >>TURN EC-ORDER-NOT-SUPPORTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB101ECORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE BADT IS SUITE-ORDER-TABLE-MISSING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X VALUE "?".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER-NOT-SUPPORTED.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION STANDARD-COMPARE("a" "b" BADT) TO R.
           DISPLAY "R=[" R "]".
           DISPLAY "AFTER".
           STOP RUN.
