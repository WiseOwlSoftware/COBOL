*>--- conformance-case
*> id: interface-inherits-a-third-prototype-that-conflicts
*> rules: [SR-11.6.3-5, 2014-SR-11.6.2-5, 2002-SR-11.5.2-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: interface-inherits-a-third-prototype-that-conflicts-control
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:11.6.3 SR5 (§2014:11.6.2 SR5, §2002:11.5.2 SR5): "If a given method-name is inherited from more than one interface, the method
*> prototype in each inherited interface shall be such that this interface conforms to all inherited interfaces."
*> The first two of the three inherited prototypes SPEAK have the same parameter, the third has none. A compiler that compares the
*> first two interfaces that have the method-name and stops there accepts the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ETHM.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
END PROGRAM P7ETHM.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7ETHA.
PROCEDURE DIVISION.
METHOD-ID. SPEAK.
DATA DIVISION.
LINKAGE SECTION.
01 X PIC 9.
PROCEDURE DIVISION USING X.
END METHOD SPEAK.
END INTERFACE P7ETHA.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7ETHB.
PROCEDURE DIVISION.
METHOD-ID. SPEAK.
DATA DIVISION.
LINKAGE SECTION.
01 X PIC 9.
PROCEDURE DIVISION USING X.
END METHOD SPEAK.
END INTERFACE P7ETHB.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7ETHC.
PROCEDURE DIVISION.
METHOD-ID. SPEAK.
PROCEDURE DIVISION.
END METHOD SPEAK.
END INTERFACE P7ETHC.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7ETHD INHERITS FROM P7ETHA P7ETHB P7ETHC. *> <<
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE P7ETHA
    INTERFACE P7ETHB
    INTERFACE P7ETHC.
END INTERFACE P7ETHD.
