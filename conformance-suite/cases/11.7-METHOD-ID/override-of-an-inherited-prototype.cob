*>--- conformance-case
*> id: override-of-an-inherited-prototype
*> rules: [SR-11.7.3-2, 2014-SR-11.7.2-2, 2002-SR-11.6.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: override-of-an-inherited-prototype-control
*> source-format: free
*>---
*> §2023:11.7.3 SR2 (§2014:11.7.2 SR2, §2002:11.6.2 SR2): "The OVERRIDE phrase shall not be specified in a method prototype."
*> P7EOVB inherits the prototype PING from P7EOVA and declares PING again, with the same signature and with OVERRIDE. A compiler that
*> has no rule on prototypes and only asks that the inherited method exist accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7EOVM.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
END PROGRAM P7EOVM.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7EOVA.
PROCEDURE DIVISION.
METHOD-ID. PING.
PROCEDURE DIVISION.
END METHOD PING.
END INTERFACE P7EOVA.
IDENTIFICATION DIVISION.
INTERFACE-ID. P7EOVB INHERITS FROM P7EOVA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE P7EOVA.
PROCEDURE DIVISION.
METHOD-ID. PING OVERRIDE. *> <<
PROCEDURE DIVISION.
END METHOD PING.
END INTERFACE P7EOVB.
