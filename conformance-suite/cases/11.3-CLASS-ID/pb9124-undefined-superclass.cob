*>--- conformance-case
*> id: pb9124-undefined-superclass
*> rules: [SR-11.3.3-2]
*> source-format: free
*> portable: unverified
*>---
*> ISO 11.3.3 SR2: "Object-class-name-2 shall be the name of a class specified in the REPOSITORY paragraph of this source
*> element." NOBASE is the one mistake: what the class inherits is not known, so
*> neither the OVERRIDE nor the INVOKE of SUPER can be judged. RefusalConsequenceTests holds the whole list of messages
*> (kb/Work PB9124).
IDENTIFICATION DIVISION. CLASS-ID. PB9124A INHERITS FROM NOBASE.
OBJECT. PROCEDURE DIVISION.
METHOD-ID. M OVERRIDE. PROCEDURE DIVISION.
INVOKE SUPER "M".
END METHOD M.
END OBJECT. END CLASS PB9124A.
