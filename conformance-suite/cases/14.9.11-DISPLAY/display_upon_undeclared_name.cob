*>--- conformance-case
*> id: display_upon_undeclared_name
*> rules: [SR-14.9.11.3-2, 2014-SR-14.9.10.2-2, 2002-SR-14.8.10.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: display_without_upon
*> source-format: free
*>---
*> §2014:14.9.10.2 SR2: "Mnemonic-name-1 shall be specified in the SPECIAL-NAMES paragraph of the environment division".
*> NOWHERE-NAMED is specified nowhere. No implementor-name is written, so nothing but this can be refused. The legal form
*> needs a device-name, which the implementor specifies (§2014:12.3.6.2 SR8): no portable program has it.
IDENTIFICATION DIVISION.
PROGRAM-ID. UPONX.
PROCEDURE DIVISION.
M1.
    DISPLAY "A" UPON NOWHERE-NAMED *> <<
    STOP RUN.
