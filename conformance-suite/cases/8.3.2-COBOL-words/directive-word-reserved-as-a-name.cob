*>--- conformance-case
*> id: directive-word-reserved-as-a-name
*> rules: [SR-8.3.2.1-2, 2014-SR-8.3.1.1-2, 2002-SR-8.3.1.1-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: directive-word-not-reserved-as-a-name
*> source-format: free
*>---
*> §2023:8.3.2.1 SR2: "Compiler-directive words, except those that are also reserved words, may be used as user-defined words
*> and system-names."
*> EVALUATE is a compiler-directive word (§2023:8.12) and a reserved word (§2023:8.9), so the marked entry gives an item a
*> name it may not have. Its control names the item DEFINE, which is a compiler-directive word only.
*> Fails if every compiler-directive word is taken as a name.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8DW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 EVALUATE PIC X(3) VALUE "ABC". *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
