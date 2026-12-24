*>--- conformance-case
*> id: source_format_fixed_after_free_reads_the_columns
*> rules: [2002-GR-7.2.18.2-1, 2014-GR-7.3.19.2-1, GR-7.3.24.3-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2002:7.2.18.2 GR1: "The SOURCE FORMAT directive indicates that the source text or library text following the
*> directive and continuing through a subsequent SOURCE FORMAT directive shall be treated as fixed form if FIXED is
*> specified, or as free form if FREE is specified". The program starts in free form. After the directive with FIXED the
*> letters in columns 1 to 6 are the sequence number area and the asterisk in column 7 makes its line a comment line
*> (§2002:6.2). After the one with FREE the text starts in column 1 again.
*> A compiler that stays in free form takes ABCDEF as a word and refuses the program. One that takes the sequence number
*> area but not the indicator displays A COMMENT LINE. One that stays in fixed form does not read the last two
*> statements.
*> The later texts have the same rule: §2014:7.3.19.2 GR1, §2023:7.3.24.3 GR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCFMT2.
PROCEDURE DIVISION.
MAIN-P.
DISPLAY "FREE FROM COLUMN 1"
>>SOURCE FORMAT IS FIXED
ABCDEF     DISPLAY "FIXED FORM"
ABCDEF*    DISPLAY "A COMMENT LINE".
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE AGAIN"
STOP RUN.
