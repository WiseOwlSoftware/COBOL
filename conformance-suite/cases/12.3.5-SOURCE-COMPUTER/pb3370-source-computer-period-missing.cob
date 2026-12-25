*>--- conformance-case
*> id: pb3370-source-computer-period-missing
*> rules: [FMT-12.3.5.2, SR-12.3.5.3-1, 2014-FMT-12.3.4.1, 2014-SR-12.3.4.2-1, 2002-SR-12.2.4.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: 2002-SR-12_2_4_2-1
*> source-format: free
*>---
*> §2023:12.3.5.3 SR1 (§2014:12.3.4.2 SR1): "If computer-name-1 is not specified, the second period in the General format may be
*> omitted." §2002:12.2.4.2 SR1: "If neither computer-name-1 nor the DEBUGGING MODE clause is specified, the second period in the
*> general format may be omitted."
*> Here the name is specified. The period after it is missing, so the paragraph runs into the
*> header that follows it; the header stands on the same line, so that line is the place whatever a compiler finds there.
*> A compiler that lets the period go in every case accepts the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. N3370SP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER PROCEDURE DIVISION. *> <<
MAIN-PARA.
    DISPLAY "N3370SP".
    STOP RUN.
