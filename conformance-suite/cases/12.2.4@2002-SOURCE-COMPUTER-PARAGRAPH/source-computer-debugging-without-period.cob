*>--- conformance-case
*> id: source-computer-debugging-without-period
*> rules: [2002-SR-12.2.4.2-1, 2002-FMT-12.2.4.1]
*> flag: {kind: syntax, at: [2002]}
*> control: 2002-FMT-12_2_4_1
*> source-format: free
*>---
*> §2002:12.2.4.2 SR1: "If neither computer-name-1 nor the DEBUGGING MODE clause is specified, the second period in the general
*> format may be omitted."
*> No name is written, but the DEBUGGING MODE clause is. The period after it is missing, so the paragraph runs into the
*> header that follows it; the header stands on the same line, so that line is the place whatever a compiler finds there.
*> A compiler that looks for a name only accepts the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCDBNP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. WITH DEBUGGING MODE PROCEDURE DIVISION. *> <<
MAIN-PARA.
    DISPLAY "START".
    STOP RUN.
