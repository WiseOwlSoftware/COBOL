*>--- conformance-case
*> id: pb2727-special-names-period-missing
*> rules: [FMT-12.3.7.2, SR-12.3.7.3-31, 2014-SR-12.3.6.2-31, 2002-SR-12.2.6.2-27]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb2727-special-names-period-missing-control
*> source-format: free
*>---
*> §2023:12.3.7.3 SR31 (§2014:12.3.6.2 SR31, §2002:12.2.6.2 SR27): "One of the separator periods may be omitted if none of the
*> clauses in the SPECIAL-NAMES paragraph is specified."
*> Two clauses are specified. The period after the last one is missing, so the paragraph runs into the header that follows it; the
*> header stands on the same line, so that line is the place whatever a compiler finds there. A compiler that lets the period go
*> in every case accepts the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. N2727SM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CLASS HEXD IS "0" THRU "9"
    DECIMAL-POINT IS COMMA DATA DIVISION. *> <<
WORKING-STORAGE SECTION.
01  X PIC X VALUE "5".
PROCEDURE DIVISION.
MAIN-P.
    IF X IS HEXD DISPLAY "DIGIT" END-IF
    STOP RUN.
