*>--- conformance-case
*> id: oo-multi-base-inherits
*> rules: [FMT-11.3.2]
*> source-format: free
*> portable: unverified
*>---
*> The below-edition twin of pb5580_multiple_inheritance (kb/Work PB5580): a CLASS-ID with two superclasses
*> (ISO §2023:11.3.2, the INHERITS repetition) is object orientation, a COBOL-2002 introduction, so at --std 85 the
*> class definition itself is refused (COBOL0900). From 2002 multiple class inheritance is implemented.
CLASS-ID. MULTIBASE INHERITS FROM BASEA BASEB.
END CLASS MULTIBASE.
CLASS-ID. BASEA.
END CLASS BASEA.
CLASS-ID. BASEB.
END CLASS BASEB.
