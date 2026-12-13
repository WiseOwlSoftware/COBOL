      *>--- conformance-case
      *> id: pb7029-sign-display-items-85
      *> rules: [1985-SR-VI.5.12.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.12.3 SR2, "The numeric data description entries to which the SIGN clause applies must
      *> be described, implicitly or explicitly, as USAGE IS DISPLAY." The SIGN clause below applies to
      *> items that are DISPLAY by default (SG-A), by an explicit USAGE IS DISPLAY (SG-B), and, written at
      *> group level, to the DISPLAY items subordinate to the group SG-G. §1985:VI.5.12.4 GR6, the
      *> separate sign is the character '+' or '-' in the leading or the trailing position.
      *> Expected: SG-A -12 with SIGN LEADING SEPARATE is "-012"; SG-B +7 with SIGN IS TRAILING SEPARATE
      *> CHARACTER is "007+"; SG-G's two items, SIGN TRAILING SEPARATE from the group, hold -5 and +3 and
      *> read "05-" and "03+", the group SG-G "05-03+".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNDISP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SG-AG.
           05  SG-A PIC S9(3) SIGN LEADING SEPARATE.
       01  SG-BG.
           05  SG-B PIC S9(3) USAGE IS DISPLAY
               SIGN IS TRAILING SEPARATE CHARACTER.
       01  SG-G SIGN IS TRAILING SEPARATE.
           05  SG-G1 PIC S99.
           05  SG-G2 PIC S99.
       PROCEDURE DIVISION.
       P1.
           MOVE -12 TO SG-A.
           MOVE 7 TO SG-B.
           MOVE -5 TO SG-G1.
           MOVE 3 TO SG-G2.
           DISPLAY SG-AG.
           DISPLAY SG-BG.
           DISPLAY SG-G.
           STOP RUN.
