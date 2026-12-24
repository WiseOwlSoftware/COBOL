*>--- conformance-case
*> id: pb4014-condition-value-when-set-to-false-above-band
*> rules: [2002-SR-13.16.61.2-2, 2014-SR-13.18.63.2-2, SR-13.18.63.3-2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4014 - a VALUE literal outside the range the USAGE clause indicates is refused (COBOL1625).
*> ISO 1989:2023 13.18.63.3 SR2, a rule of 2002 (§2002:13.16.61.2 SR2) and 2014 (§2014:13.18.63.2 SR2) too - "If the category of the subject of the entry is
*> numeric, all literals in the VALUE clause shall be numeric and shall be permissible values within the range indicated by
*> the PICTURE clause or the USAGE clause." The band of a fixed-width binary usage is the native one of its byte width
*> (13.18.60.4 GR12 allows the implementor a wider range than the minimum; docs/CONFORMANCE.md DOC-A.1-206).
*> The rule is one for all formats, and a condition-name has its conditional variable's characteristics (13.18.63.4 GR19).
*> The value of the FALSE phrase, 128, is above the band of BINARY-CHAR.
*> One literal is out of band in each program of this family, so each arm of the screen has a refusal of its own; the in-band
*> edges are pb3997_value_binary_usage_band_edges_2002.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4014K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B6 USAGE BINARY-CHAR VALUE 0.
   88 B6-C VALUE 5 WHEN SET TO FALSE 128.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "RAN"
    STOP RUN.
