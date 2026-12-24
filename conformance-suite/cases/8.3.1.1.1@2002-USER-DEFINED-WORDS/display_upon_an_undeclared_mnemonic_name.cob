*>--- conformance-case
*> id: display_upon_an_undeclared_mnemonic_name
*> rules: [2002-GR-8.3.1.1.1.16-p1, 2014-GR-8.3.1.1.1.16-p1]
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.3.1.1.1.16 p1: "A mnemonic-name identifies an implementor-named device-name, feature-name, or switch-name.
*> This relationship is established in the SPECIAL-NAMES paragraph." This program has no such paragraph, so the word
*> after UPON is no mnemonic-name, whatever device-names an implementation has, and the statement is illegal; a compiler
*> that accepts it fails. The later text has the same rule: §2014:8.3.1.1.1.16 p1.
IDENTIFICATION DIVISION.
PROGRAM-ID. RMNEM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "X" UPON SUITE-NO-SUCH-MNEMONIC
    STOP RUN.
