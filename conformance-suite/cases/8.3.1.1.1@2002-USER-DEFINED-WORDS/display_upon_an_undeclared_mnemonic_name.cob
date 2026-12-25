*>--- conformance-case
*> id: display_upon_an_undeclared_mnemonic_name
*> rules: [2002-GR-8.3.1.1.1.16-p1, 2014-GR-8.3.1.1.1.16-p1,
*>    GR-8.3.2.2.16-p1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The program has no SPECIAL-NAMES paragraph, so its text shows
*>    that the word after UPON is no mnemonic-name"}
*> control: suite14_device_mnemonic_in_display
*> source-format: free
*>---
*> §2002:8.3.1.1.1.16 p1: "A mnemonic-name identifies an implementor-named device-name, feature-name, or switch-name.
*> This relationship is established in the SPECIAL-NAMES paragraph." This program has no such paragraph, so the word
*> after UPON is no mnemonic-name, whatever device-names an implementation has, and the statement is illegal; a compiler
*> that accepts it fails. The later texts have the same rule: §2014:8.3.1.1.1.16 p1, §2023:8.3.2.2.16 p1.
IDENTIFICATION DIVISION.
PROGRAM-ID. RMNEM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "X" UPON SUITE-NO-SUCH-MNEMONIC *> <<
    STOP RUN.
