*>--- conformance-case
*> id: classification-clause-without-its-period
*> rules: [SR-12.3.6.3-4, 2014-SR-12.3.5.2-4, 2002-SR-12.2.5.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: classification-clause-without-its-period-control
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:12.3.6.3 SR4 (§2014:12.3.5.2 SR4, §2002:12.2.5.2 SR4): "If neither computer-name-1 nor any of the optional clauses is
*> specified, the second period in the General format may be omitted."
*> No computer-name is written, but the CHARACTER CLASSIFICATION clause is. The period after it is missing, so the paragraph runs into
*> the header that follows it; the header stands on the same line, so that line is the place whatever a compiler finds there. A
*> compiler that requires the period only after a computer-name or a PROGRAM COLLATING SEQUENCE clause accepts the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ECLP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT DATA DIVISION. *> <<
WORKING-STORAGE SECTION.
01 X PIC X.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
