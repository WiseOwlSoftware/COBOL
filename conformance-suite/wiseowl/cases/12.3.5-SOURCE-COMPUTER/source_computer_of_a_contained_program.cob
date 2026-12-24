*>--- conformance-case
*> id: source_computer_of_a_contained_program
*> rules: [GR-12.3.5.4-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.3.5.4 GR1: "All clauses of the SOURCE-COMPUTER paragraph apply to the source unit in which they are explicitly
*> or implicitly specified and to any source unit contained within that source unit."
*> The paragraph of 2023 holds a computer-name alone, and "A computer-name may identify the computer upon which the
*> compilation unit is to be compiled" (§2023:8.3.2.3.4). To WiseOwl COBOL it is documentation: the containing program names
*> a source computer, the contained one takes it over, and both run as they do without the paragraph. The row is
*> ruled implementor-only (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCOUTER.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SOME-MACHINE.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OUTER"
    CALL "SRCINNER"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCINNER.
PROCEDURE DIVISION.
SUB-P.
    DISPLAY "INNER"
    GOBACK.
END PROGRAM SRCINNER.
END PROGRAM SRCOUTER.
