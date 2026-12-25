*>--- conformance-case
*> id: pb33_numval_c_format_validation
*> rules: [AR-15.68.3-4, RV-15.6-T21.88, 2014-AR-15.63.2-5,
*>    2014-RV-15.63.3-2, 2014-AR-15.63.2-1, 2014-AR-15.63.2-4,
*>    AR-15.68.3-3, AR-15.68.3-1, RV-15.68.4-3, 2014-RV-15.6-T22.57]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> ISO 15.68.3 r4a: "Argument-1 shall have one of the following two
      *> formats" — the sign-before-currency form and the trailing sign/CR/DB
      *> form. 15.3: "If the evaluation of an argument results in an incorrect
      *> value for that argument … the EC-ARGUMENT-FUNCTION exception condition
      *> is set to exist", and when checking is not enabled the same clause
      *> leaves the result implementor-defined.
      *>
      *> NUMVAL-C ENFORCED NEITHER (fix-queue PB33). It stripped the currency and
      *> the grouping separators and delegated to NUMVAL, checking nothing —
      *> while its validating twin TEST-NUMVAL-C (15.94, whose entire job is this
      *> rule) implemented both formats exactly. The validating twin was fixed
      *> and the value-producing one was not.
      *>
      *> ⛔ AND IT WAS NOT MERELY A MISSING DEFAULT: `NUMVAL-C("12$34")` returned
      *> 1234 — a WRONG ANSWER — where TEST-NUMVAL-C correctly reports an error at
      *> position 3. Interior currency is not either format.
      *>
      *> The fix routes NUMVAL-C through TestNumvalC, so the rule has ONE
      *> implementation and the two functions cannot disagree. The digit cap
      *> already worked this way (PB33's landed half); now the whole rule does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB33NUMVALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V99.
       01 T PIC S9(4).
01  R-E PIC +999999999.99.
01  T-E PIC +9999.
       PROCEDURE DIVISION.
       MAIN.
      *> ── CONFORMING (both 15.68.3 r4a formats) — the value is unchanged. ──
           COMPUTE R = FUNCTION NUMVAL-C("$1,234.5").
           MOVE R TO R-E
           DISPLAY "01-A-FORM=" R-E.
           COMPUTE R = FUNCTION NUMVAL-C("-$890.05").
           MOVE R TO R-E
           DISPLAY "02-A-SIGNED=" R-E.
           COMPUTE R = FUNCTION NUMVAL-C("$1,234.5CR").
           MOVE R TO R-E
           DISPLAY "03-B-CR=" R-E.
           COMPUTE R = FUNCTION NUMVAL-C("$12.34-").
           MOVE R TO R-E
           DISPLAY "04-B-TRAIL=" R-E.
      *> r4a's grouping is `digit [, digit]…` with NO 3-digit constraint.
           COMPUTE R = FUNCTION NUMVAL-C("$1,23,4.5").
           MOVE R TO R-E
           DISPLAY "05-ODD-GROUPS=" R-E.
      *> ── NONCONFORMING — 15.3's implementor-defined result with checking OFF.
      *> Each is paired with TEST-NUMVAL-C, which reports the offending position:
      *> the two functions now share ONE validator and cannot disagree. ──
           COMPUTE R = FUNCTION NUMVAL-C("$1,2X4.5").
           COMPUTE T = FUNCTION TEST-NUMVAL-C("$1,2X4.5").
           MOVE T TO T-E
           DISPLAY "06-BADCHAR POS=" T-E.
      *> The wrong answer this fix removes: interior currency used to give 1234.
           COMPUTE R = FUNCTION NUMVAL-C("12$34").
           COMPUTE T = FUNCTION TEST-NUMVAL-C("12$34").
           MOVE T TO T-E
           DISPLAY "07-INTERIOR-CUR POS=" T-E.
           COMPUTE R = FUNCTION NUMVAL-C("1.2.3").
           COMPUTE T = FUNCTION TEST-NUMVAL-C("1.2.3").
           MOVE T TO T-E
           DISPLAY "08-TWO-DECIMALS POS=" T-E.
           STOP RUN.
