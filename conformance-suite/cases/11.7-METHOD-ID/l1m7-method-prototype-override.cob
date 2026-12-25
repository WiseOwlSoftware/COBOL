      *>--- conformance-case
      *> id: l1m7-method-prototype-override
      *> rules: [SR-11.7.3-2, 2014-SR-11.7.2-2, 2002-SR-11.6.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: l1m7-method-prototype-override-control
      *> source-format: fixed
      *>---
      *> ISO §2023:11.7.3 SR2 — OVERRIDE on a METHOD-ID inside an
      *> INTERFACE-ID (a method prototype).
      *> Rule: "The OVERRIDE phrase shall not be specified in a method
      *> prototype."
      *> cite.py: OK  §2023:11.7.3 SR2  (Syntax rules)
      *> "Method definitions within an interface definition define
      *> method prototypes."
      *> cite.py: OK  §2023:9.3.7   (Method prototypes)
      *> General format §2023:11.7.2: METHOD-ID. method-name-1 [ OVERRIDE ]
      *> [ IS FINAL ] . — so `METHOD-ID. PING OVERRIDE.` is otherwise
      *> well-formed, and IS FINAL is NOT written, so SR8 (the sibling
      *> fixture l1c18-method-prototype-final) is not violated.  The
      *> prototype body is the same empty shape as that fixture's.
      *> Expected: COBOL4212 with the prototype message head.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7OVM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1M7OVM.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1M7OVI.
       PROCEDURE DIVISION.
<<     METHOD-ID. PING OVERRIDE.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE L1M7OVI.
