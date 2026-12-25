*>--- conformance-case
*> id: locale-symbolic-character-2002
*> rules: [2002-SR-12.2.6.2-11]
*> flag: {kind: syntax, at: [2002]}
*> control: suite14_special_names_literals
*> source-format: free
*>---
*> §2002:12.2.6.2 SR11: "Literal-1, literal-2, literal-3, literal-4, literal-5, literal-6, and literal-9 shall not specify a
*> symbolic-character figurative constant."
*> The literal of the LOCALE clause is the symbolic-character SA. The clauses stand in the order of §2002:12.2.6.1; suite14-locale-
*> symbolic-character has the order of the later standards.
IDENTIFICATION DIVISION.
PROGRAM-ID. S02SYLS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SA IS 1
    LOCALE LX IS ALL SA. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
