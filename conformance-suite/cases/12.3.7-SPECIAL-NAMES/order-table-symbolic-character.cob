*>--- conformance-case
*> id: order-table-symbolic-character
*> rules: [SR-12.3.7.3-11, 2014-SR-12.3.6.2-11, 2002-SR-12.2.6.2-11]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: suite14_ordering_name_in_standard_compare
*> requires: [A.3-25, A.4.9]
*> source-format: free
*>---
*> §2023:12.3.7.3 SR11 (§2014:12.3.6.2 SR11 and §2002:12.2.6.2 SR11 the same for this case): literal-9 shall not specify a
*> symbolic-character figurative constant.
*> Literal-9 is the figurative constant of the symbolic-character SA.
IDENTIFICATION DIVISION.
PROGRAM-ID. S12OTSC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SA IS 5
    ORDER TABLE OT IS ALL SA. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
