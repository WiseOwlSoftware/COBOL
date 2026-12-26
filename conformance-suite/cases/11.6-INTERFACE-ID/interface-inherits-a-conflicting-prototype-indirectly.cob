*>--- conformance-case
*> id: interface-inherits-a-conflicting-prototype-indirectly
*> rules: [SR-11.6.3-5, 2014-SR-11.6.2-5, 2002-SR-11.5.2-5]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: interface-inherits-a-conflicting-prototype-indirectly-control
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:11.6.3 SR5 (§2014:11.6.2 SR5, §2002:11.5.2 SR5): "If a given method-name is inherited from more than one interface, the method
*> prototype in each inherited interface shall be such that this interface conforms to all inherited interfaces."
*> P7ECHD inherits SPEAK with a parameter from P7ECHA through P7ECHB, which declares only TALK, and SPEAK without a parameter from
*> P7ECHC, so it cannot conform to both. A compiler that compares only the prototypes written in the interfaces that the INHERITS
*> clause names accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ECHM.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
END PROGRAM P7ECHM.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7ECHA.
PROCEDURE DIVISION.
METHOD-ID. SPEAK.
DATA DIVISION.
LINKAGE SECTION.
01 X PIC 9.
PROCEDURE DIVISION USING X.
END METHOD SPEAK.
END INTERFACE P7ECHA.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7ECHB INHERITS FROM P7ECHA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE P7ECHA.
PROCEDURE DIVISION.
METHOD-ID. TALK.
PROCEDURE DIVISION.
END METHOD TALK.
END INTERFACE P7ECHB.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7ECHC.
PROCEDURE DIVISION.
METHOD-ID. SPEAK.
PROCEDURE DIVISION.
END METHOD SPEAK.
END INTERFACE P7ECHC.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7ECHD INHERITS FROM P7ECHB P7ECHC. *> <<
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE P7ECHB
    INTERFACE P7ECHC.
END INTERFACE P7ECHD.
