*>--- conformance-case
*> id: repository_exceptions_of_a_method
*> rules: [GR-8.13-p1, 2002-GR-8.13-p2, 2014-GR-8.13-p1, GR-9.3.8.2.3-9, 2002-GR-9.3.7.1.2-9, 2014-GR-9.3.8.1.2-9]
*> accept: {from: 2002}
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
*> 9a). The method of the class here raises EC-USER-ONE and the class
*> implements C8BRXI, whose method raises it too.
*> Fails if the repository has the interface without its exception: the
*> class is refused. repository-exception-not-in-the-interface, whose class
*> implements C8BRXN, shows that the rule is checked.
IDENTIFICATION DIVISION.
CLASS-ID. C8BRXK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE C8BRXI
    INTERFACE C8BRXN.
IDENTIFICATION DIVISION.
FACTORY. IMPLEMENTS C8BRXI. PROCEDURE DIVISION. IDENTIFICATION DIVISION. METHOD-ID. RUNIT. PROCEDURE DIVISION RAISING EC-USER-ONE. DISPLAY "RUN". END METHOD RUNIT. END FACTORY. *> <<
END CLASS C8BRXK.
IDENTIFICATION DIVISION.
PROGRAM-ID. C8BRXM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS C8BRXK.
PROCEDURE DIVISION.
M1.
    INVOKE C8BRXK "RUNIT"
    STOP RUN.
END PROGRAM C8BRXM.
