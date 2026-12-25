*>--- conformance-case
*> id: prototype-after-an-interface
*> rules: [SR-10.6.2-1, 2014-SR-10.6.2-1, 2002-SR-10.5.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: prototype-after-an-interface-control
*> source-format: free
*>---
*> §2023:10.6.2 SR1: "Within a compilation group, function-prototypes and program-prototypes shall precede all other types
*> of source units."
*> The program prototype PAIP follows an interface.
*> Fails if a compiler takes an interface, which has no executable code either, for a prototype.
IDENTIFICATION DIVISION.
INTERFACE-ID. PAII.
END INTERFACE PAII.
IDENTIFICATION DIVISION.
PROGRAM-ID. PAIP IS PROTOTYPE. *> <<
PROCEDURE DIVISION.
END PROGRAM PAIP.
IDENTIFICATION DIVISION.
PROGRAM-ID. PAIM.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
END PROGRAM PAIM.
