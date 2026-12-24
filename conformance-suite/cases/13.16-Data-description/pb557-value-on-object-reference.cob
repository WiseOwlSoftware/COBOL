*>--- conformance-case
*> id: pb557-value-on-object-reference
*> rules: [SR-13.18.63.3-9, SR-13.16.3-10, 2014-SR-13.16.2-10]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb557-value-on-object-reference-ok
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR9: "The VALUE clause shall not be specified if
      *> a USAGE clause with a phrase of FUNCTION-POINTER, MESSAGE-TAG,
      *> OBJECT-REFERENCE, or PROGRAM-POINTER is also specified."
      *> This leg: an object reference with a VALUE clause (NULL, so that
      *> nothing else is wrong with the literal).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB557OBJVAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE VALUE NULL. *> <<
PROCEDURE DIVISION.
MAIN.
    DISPLAY "OK"
    STOP RUN.
