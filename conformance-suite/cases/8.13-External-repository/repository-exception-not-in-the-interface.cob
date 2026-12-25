*>--- conformance-case
*> id: repository-exception-not-in-the-interface
*> rules: [GR-8.13-p1, 2002-GR-8.13-p2, 2014-GR-8.13-p1, GR-9.3.8.2.3-9, 2002-GR-9.3.7.1.2-9, 2014-GR-9.3.8.1.2-9]
*> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text states the rule among its rules of conformance"}
*> control: repository_exceptions_of_a_method
*> files: [C8BRXI.cbl, C8BRXN.cbl]
*> compilations: ["C8BRXI.cbl update", "C8BRXN.cbl update", "{self}"]
*> source-format: free
*>---
*> §2023:8.13 p1 (§2002:8.13 p2, §2014:8.13 p1): the external repository
*> has "the exceptions that may be raised by the runtime element". Two
*> interfaces are compiled first, with the update asked for: the method
*> RUNIT of C8BRXI has the phrase RAISING EC-USER-ONE, that of C8BRXN has
*> none.
*> "If an exception-name is specified in the RAISING phrase in interface-1,
*> the corresponding RAISING phrase in interface-2 specifies the same
*> exception-name" (§2023:9.3.8.2.3 9a, §2014:9.3.8.1.2 9a, §2002:9.3.7.1.2
*> 9a). The method of the class here raises EC-USER-ONE, and the class
*> implements C8BRXN, whose method does not raise it.
*> Fails if the class is accepted in silence.
*> The text does not say at which line the difference is reported, so the
*> factory definition is one line.
IDENTIFICATION DIVISION.
CLASS-ID. C8BRXL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE C8BRXI
    INTERFACE C8BRXN.
IDENTIFICATION DIVISION.
FACTORY. IMPLEMENTS C8BRXN. PROCEDURE DIVISION. IDENTIFICATION DIVISION. METHOD-ID. RUNIT. PROCEDURE DIVISION RAISING EC-USER-ONE. DISPLAY "RUN". END METHOD RUNIT. END FACTORY. *> <<
END CLASS C8BRXL.
IDENTIFICATION DIVISION.
PROGRAM-ID. C8BRXO.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C8BRXL.
PROCEDURE DIVISION.
M1.
    INVOKE C8BRXL "RUNIT"
    STOP RUN.
END PROGRAM C8BRXO.
