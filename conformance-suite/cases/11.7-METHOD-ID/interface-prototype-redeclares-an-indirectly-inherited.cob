*>--- conformance-case
*> id: interface-prototype-redeclares-an-indirectly-inherited
*> rules: [SR-11.7.3-4, 2014-SR-11.7.2-4, 2002-SR-11.6.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: interface-prototype-redeclares-an-indirectly-inherited-control
*> source-format: free
*>---
*> §2023:11.7.3 SR4 b) (§2014:11.7.2 SR4 b)): "if this method definition is contained in an interface definition, no inherited method
*> prototype shall have the same method resolution signature as the method prototype declared by this method definition"; at 2002
*> (§2002:11.6.2 SR4 b)) "the same name".
*> P7EINC inherits PING from P7EINA through P7EINB, which declares only TALK, and declares PING again with the same signature. A
*> compiler that compares a prototype only with those written in the interfaces of the INHERITS clause accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7EINM.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
END PROGRAM P7EINM.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7EINA.
PROCEDURE DIVISION.
METHOD-ID. PING.
PROCEDURE DIVISION.
END METHOD PING.
END INTERFACE P7EINA.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7EINB INHERITS FROM P7EINA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE P7EINA.
PROCEDURE DIVISION.
METHOD-ID. TALK.
PROCEDURE DIVISION.
END METHOD TALK.
END INTERFACE P7EINB.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7EINC INHERITS FROM P7EINB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE P7EINB.
PROCEDURE DIVISION.
METHOD-ID. PING. *> <<
PROCEDURE DIVISION.
END METHOD PING.
END INTERFACE P7EINC.
