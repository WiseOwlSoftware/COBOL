*>--- conformance-case
*> id: usage_object_reference_without_active_class
*> rules: [SR-13.18.60.3-16, 2014-SR-13.18.60.2-16,
*>    2002-SR-13.16.58.2-15]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.60.3 SR16: "The ACTIVE-CLASS phrase may be
*> specified only in a factory definition, an instance
*> definition, or the linkage or local-storage section of a
*> method definition."
*> The control of pb389-active-class-outside-class: the same
*> program with the violation removed (the object reference has
*> no ACTIVE-CLASS phrase).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C022.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
