      *>--- conformance-case
      *> id: prototype-second-formal-differs
      *> rules: [SR-13.7.3-2, 2014-SR-13.7.2-2, 2002-SR-13.6.2-2,
      *>    SR-10.6.2-2, 2014-SR-10.6.2-2, 2002-SR-10.5.2-2]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the
      *>    prototype and the definition: their second formal
      *>    parameters differ"}
      *> control: prototype-second-formal-differs-control
      *> source-format: fixed
      *>---
      *> §2023:13.7.3 SR2 (§2014:13.7.2 SR2, §2002:13.6.2 SR2): "The
      *> description of the formal parameters" of a program prototype
      *> "shall match the description of the formal parameters" in the
      *> program definition. The first formal parameters are the same;
      *> the second is PIC 9(4) in the prototype and PIC X(4) in the
      *> definition. Fails if only the first ones are compared.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. PRSECF IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC X(3).
<<     01  L-B PIC 9(4).
       PROCEDURE DIVISION USING L-A L-B.
       END PROGRAM PRSECF.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. PRSECF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC X(3).
<<     01  L-B PIC X(4).
       PROCEDURE DIVISION USING L-A L-B.
       P-MAIN.
           GOBACK.
       END PROGRAM PRSECF.
