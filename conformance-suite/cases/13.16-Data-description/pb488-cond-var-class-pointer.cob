*>--- conformance-case
*> id: pb488-cond-var-class-pointer
*> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24, SR-13.16.3-24,
*>    SR-13.18.60.3-11, GR-8.5.2.1-T2.9, 2002-GR-8.5.2-T3.8,
*>    2014-GR-8.5.2-T3.8]
*> flag: {kind: syntax, at: {from: 2002}, why: "The usage that gives the class is written in the entry"}
*> control: pb488-cond-var-class-pointer-ok
*> source-format: free
*>---
*> ISO 1989:2023 13.16.3 syntax rule 24 e) / 13.18.60.3 syntax rule 11 - a data item of the class pointer
*> shall not be a conditional variable.
*>
*> kb/Work PB488: the binder accepted this and the emitter then wrote `if ((P == NULLL))` into the generated
*> C#, so the user's diagnostic was a RAW ROSLYN ERROR - `error CS0103: The name 'NULLL' does not exist in
*> the current context` - about an identifier that appears nowhere in their program. USAGE POINTER is a
*> COBOL-2002 addition, so 85 rejects it at its own introduction gate instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-CLASS-POINTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       88 P-NULL VALUE 0.  *> <<
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
