*>--- conformance-case
*> id: prototypes-of-one-name-with-other-parameters
*> rules: [2002-SR-8.4.5.4-p3]
*> flag: {kind: syntax, at: [2002]}
*> control: prototypes-of-one-name-with-other-parameters-control
*> source-format: free
*>---
*> §2002:8.4.5.4: "The methods declared in an interface definition shall have unique method-names within that
*> interface definition." The two prototypes SHOW of the first interface have parameters of different
*> descriptions, which makes them two at 2014, where the rule is on the method resolution signature, and
*> not at 2002.
*> Fails if a compiler applies the rule of 2014 at 2002.
IDENTIFICATION DIVISION.
PROGRAM-ID. IPDPAR.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
END PROGRAM IPDPAR.
IDENTIFICATION DIVISION.
INTERFACE-ID. IPDPAR1.
PROCEDURE DIVISION.
METHOD-ID. SHOW.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
PROCEDURE DIVISION USING P.
END METHOD SHOW.
METHOD-ID. SHOW. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 Q PIC X(6).
PROCEDURE DIVISION USING Q.
END METHOD SHOW.
END INTERFACE IPDPAR1.
IDENTIFICATION DIVISION.
INTERFACE-ID. IPDPAR2.
PROCEDURE DIVISION.
METHOD-ID. SHOW.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
PROCEDURE DIVISION USING P.
END METHOD SHOW.
END INTERFACE IPDPAR2.
