      *>--- conformance-case
      *> id: floating-edited-value-of-a-fixed-literal
      *> rules: [SR-13.18.63.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: floating-edited-value-literal-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR6: "Literals for fixed-point formats shall
      *> be specified as fixed-point, while literals for floating-point
      *> formats shall be specified as floating-point". The item is a
      *> floating-point one, 12.5 a fixed-point literal that is not
      *> zero, whose value the item can hold. Fails if the program is
      *> accepted with no diagnostic at the marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALEDP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 NE1 PIC 9.9(5)E+99 VALUE 12.5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY NE1.
           STOP RUN.
