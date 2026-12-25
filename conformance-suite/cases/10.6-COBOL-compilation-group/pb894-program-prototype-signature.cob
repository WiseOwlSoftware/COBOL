*>--- conformance-case
*> id: pb894-program-prototype-signature
*> rules: [SR-10.6.2-2, SR-13.7.3-2, 2014-SR-10.6.2-2, 2014-SR-13.7.2-2,
*>    2002-SR-10.5.2-2, 2002-SR-13.6.2-2]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the
*>    prototype and the definition: their signatures differ"}
*> control: pb894-program-prototype-signature-control
*> source-format: free
*>---
      *> ISO 10.6.2 SR2: "If a compilation group contains both a program
      *> definition and a program prototype definition with the same
      *> externalized name, the signatures of these two compilation units
      *> shall be the same." The prototype's formal is PIC 9(4), the
      *> definition's PIC X(4). kb/Work PB894.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGNS IS PROTOTYPE. *> <<
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC 9(4). *> <<
       PROCEDURE DIVISION USING L-N.
       END PROGRAM PGNS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGNS. *> <<
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-N PIC X(4). *> <<
       PROCEDURE DIVISION USING L-N.
       P-MAIN.
           GOBACK.
       END PROGRAM PGNS.
