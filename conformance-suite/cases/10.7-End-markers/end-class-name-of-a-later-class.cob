*>--- conformance-case
*> id: end-class-name-of-a-later-class
*> rules: [SR-10.7.3-4, 2014-SR-10.7.2-4, 2002-SR-10.6.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: end-class-name-of-a-later-class-control
*> source-format: free
*>---
*> §2023:10.7.3 SR4 (§2014:10.7.2 SR4 the same, of a class-name): "Object-class-name-1 shall be identical to the object-class-name declared
*> in the corresponding CLASS-ID paragraph." The end marker of the first class names the second class, whose CLASS-ID
*> paragraph follows. Fails if the name of any class of the source is accepted.
IDENTIFICATION DIVISION.
CLASS-ID. ENDCLTA.
END CLASS ENDCLTB. *> <<
IDENTIFICATION DIVISION.
CLASS-ID. ENDCLTB.
END CLASS ENDCLTB.
IDENTIFICATION DIVISION.
PROGRAM-ID. ENDCLT.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM ENDCLT.
