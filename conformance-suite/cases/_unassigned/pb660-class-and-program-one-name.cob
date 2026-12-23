*>--- conformance-case
*> id: pb660-class-and-program-one-name
*> rules: [2014-GR-8.3.1.1.1-p10]
*> source-format: free
*> portable: unverified
*>---
*> ISO 1989:2023 8.3.2.2, FIRST sentence - an outermost PROGRAM definition and an object-CLASS definition in
*> one compilation group externalize the same name: "Within a run unit, all instances of a given name that is
*> externalized to the operating environment shall identify the same kind of entity or item." Its list item 1
*> puts BOTH in the externalized population ("program-names of outermost programs, object-class-names,
*> function-prototype-names, interface-names, method-names, program-prototype-names, property-names, and
*> user-function-names").
*> THE SIBLING SWEEP FIXTURE (kb/Work PB660): before that landing every definition namespace policed only
*> ITSELF - class-vs-class and interface-vs-class (one code, COBOL0820, since kb/Work PB1784) under 8.4.6.4's own
*> uniqueness sentences, function-vs-function by COBOL1508, program-vs-program by nothing at all - so no
*> check ever compared a definition of one kind against a definition of another and this compiled clean.
*> COBOL2213 is now the ONE check over 8.3.2.2's whole list. It does NOT restate 8.4.6.4: a class/class or
*> class/interface pair sharing the declared WORD is left to COBOL0820, which owns that sentence.
*> reject-at begins at 2002 because a CLASS-ID definition is a COBOL-2002 introduction.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB660XM.
PROCEDURE DIVISION.
MAIN-M.
    DISPLAY "OK".
    GOBACK.
END PROGRAM PB660XM.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB660BOTH.
PROCEDURE DIVISION.
MAIN-P.
    GOBACK.
END PROGRAM PB660BOTH.
IDENTIFICATION DIVISION.
CLASS-ID. PB660BOTH.
END CLASS PB660BOTH.
