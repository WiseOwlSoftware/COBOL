*>--- conformance-case
*> id: pb9782_prototype_of_other_signature
*> rules: [2014-SR-11.7.2-4, SR-11.7.3-4]
*> accept: {from: 2014}
*> source-format: free
*>---
*> kb/Work PB9782 - §2023:11.7.3 SR4 b): "no inherited method prototype shall have
*> the same method resolution signature as the method prototype declared by this
*> method definition". The signature describes each parameter by its clauses, the
*> PICTURE clause among them (§2023:9.3.5.3 6) f)). IA's M has the parameter
*> PIC X(4), and IB, which inherits IA, declares an M with a group of four
*> characters, which has no PICTURE clause: the names are equal, the signatures are
*> not. The two prototypes conform, so SR9 holds: a group that is not strongly typed
*> is "considered to be equivalent to an elementary alphanumeric data item of the
*> same length" (§2023:9.3.8.2.3).
*> The program is accepted and shows OK; it fails if the names alone are compared.
IDENTIFICATION DIVISION.
INTERFACE-ID. IA.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE IA.
IDENTIFICATION DIVISION.
INTERFACE-ID. IB INHERITS FROM IA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE IA.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P.
   05 P1 PIC X(4).
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE IB.
IDENTIFICATION DIVISION.
PROGRAM-ID. PM.
PROCEDURE DIVISION.
    DISPLAY "OK".
    STOP RUN.
END PROGRAM PM.
