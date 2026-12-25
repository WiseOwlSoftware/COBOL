*>--- conformance-case
*> id: interface-prototype-of-another-signature-2002
*> rules: [2002-SR-11.6.2-4]
*> flag: {kind: syntax, at: [2002]}
*> control: interface-prototype-of-another-signature-2002-control
*> source-format: free
*>---
*> §2002:11.6.2 SR4 b): "no inherited method prototype shall have the same name as the method prototype declared by this method definition". IPNB inherits the prototype M of IPNA and
*> declares an M whose parameter is a group where that of IPNA is elementary. COBOL 2002 compares the names, whatever the parameters are; from COBOL 2014 on the rule compares the method
*> resolution signatures, and the program is legal (interface_prototype_of_another_signature).
IDENTIFICATION DIVISION.
INTERFACE-ID. IPNA.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE IPNA.
IDENTIFICATION DIVISION.
INTERFACE-ID. IPNB INHERITS FROM IPNA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE IPNA.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P.
   05 P1 PIC X(4).
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE IPNB.
IDENTIFICATION DIVISION.
PROGRAM-ID. IPNM.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM IPNM.
