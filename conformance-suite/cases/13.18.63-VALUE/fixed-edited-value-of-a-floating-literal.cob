      *>--- conformance-case
      *> id: fixed-edited-value-of-a-floating-literal
      *> rules: [SR-13.18.63.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: numeric-edited-value-literal-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR6: "Literals for fixed-point formats shall
      *> be specified as fixed-point, while literals for floating-point
      *> formats shall be specified as floating-point". The item is a
      *> fixed-point one, 1.5E+2 a floating-point literal, whose value
      *> 150 the item can hold. Fails if the program is accepted with
      *> no diagnostic at the marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALEDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 NE1 PIC ZZ9.99 VALUE 1.5E+2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY NE1.
           STOP RUN.
