*>--- conformance-case
*> id: locale_fields_in_use
*> rules: [GR-8.2.2-T1, GR-8.2.2-p1]
*> accept: {from: 2023}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:8.2.2: the table names the fields of LC_MONETARY and LC_TIME that the COBOL specification refers to. What a field holds is
*> the locale's; a program sees that two uses of one field agree, and that the same uses with another locale do not.
*>  MONEY  1234567.89 and -1234567.89, edited for the locale (§2023:13.18.40: its currency string, decimal and grouping
*>         separators and signs), read back by NUMVAL-C with that locale (§2023:15.68.3 AR5b: currency_symbol, mon_decimal_point,
*>         mon_thousands_sep, mon_grouping, positive_sign, negative_sign, frac_digits, p_cs_precedes, n_cs_precedes) as the same
*>         values, for each of two locales that write money differently.
*>  DATE   LOCALE-DATE writes the date by d_fmt (§2023:15.52.4 RV2), which SUITE-OTHER-LC-TIME has another of.
*>  TIME   LOCALE-TIME and LOCALE-TIME-FROM-SECONDS both write by t_fmt: 13:45:07 is second 49507, and SUITE-OTHER-LC-TIME, which has
*>         another t_fmt, writes it as another text.
*> Fails if one of the uses takes a field from elsewhere than from the named locale, or if the locale has no effect on it.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8LFN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE LM IS SUITE-OTHER-LC-MONETARY
    LOCALE LD IS SUITE-OTHER-LC-TIME.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 M1 PIC +$9(7).99 LOCALE IS L1 SIZE IS 40 USAGE NATIONAL.
01 M2 PIC +$9(7).99 LOCALE IS LM SIZE IS 40 USAGE NATIONAL.
01 X1 PIC N(40).
01 X2 PIC N(40).
01 V1 PIC S9(7)V99.
01 V2 PIC S9(7)V99.
01 V-OUT PIC -(7)9.99.
01 D1 PIC X(40).
01 D2 PIC X(40).
01 D3 PIC X(40).
01 T1 PIC X(40).
01 T2 PIC X(40).
01 T3 PIC X(40).
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1234567.89 TO M1
    MOVE 1234567.89 TO M2
    PERFORM READ-BACK
    MOVE -1234567.89 TO M1
    MOVE -1234567.89 TO M2
    PERFORM READ-BACK
    MOVE FUNCTION LOCALE-DATE("20021231" L1) TO D1
    MOVE FUNCTION LOCALE-DATE("20021230" L1) TO D2
    MOVE FUNCTION LOCALE-DATE("20021231" LD) TO D3
    IF D1 NOT = D2 AND D1 NOT = D3 DISPLAY "DATE FORMAT" ELSE DISPLAY "DATE WRONG" END-IF
    MOVE FUNCTION LOCALE-TIME("134507" L1) TO T1
    MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(49507 L1) TO T2
    MOVE FUNCTION LOCALE-TIME("134507" LD) TO T3
    IF T1 = T2 AND T1 NOT = T3 DISPLAY "TIME FORMAT" ELSE DISPLAY "TIME WRONG" END-IF
    STOP RUN.
READ-BACK.
    MOVE M1 TO X1
    MOVE M2 TO X2
    IF X1 = X2 DISPLAY "MONEY WRITTEN ALIKE" ELSE DISPLAY "MONEY WRITTEN DIFFERENTLY" END-IF
    COMPUTE V1 = FUNCTION NUMVAL-C(X1 LOCALE L1)
    COMPUTE V2 = FUNCTION NUMVAL-C(X2 LOCALE LM)
    MOVE V1 TO V-OUT
    DISPLAY "MONEY " V-OUT
    MOVE V2 TO V-OUT
    DISPLAY "MONEY " V-OUT.
