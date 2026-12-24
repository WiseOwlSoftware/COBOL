      *>--- conformance-case
      *> id: suite14_call_nested_conformance
      *> rules: [SR-14.9.4.3-25, 2014-SR-14.9.4.2-25,
      *>    2002-SR-14.8.4.2-22]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2, format 3, SR25: "The rules for conformance
      *> specified in 14.8, Conformance for parameters and returning
      *> items, apply."
      *> The legal side, with a NESTED phrase. By reference, A has the
      *> clauses of its formal parameter FA (§2014:14.8.1.2.1). By
      *> content, "If the formal parameter is numeric, the conformance
      *> rules are the same as for a COMPUTE statement"
      *> (§2014:14.8.1.2.2), so the two-digit N conforms to FN with six
      *> digits and two decimal places; otherwise they are "the same as
      *> for a MOVE statement", so the two-character X conforms to the
      *> five-character FX. (A CALL statement without NESTED and
      *> without a program-specifier asks for the same length instead.)
      *> The returning items have the same clauses (§2014:14.8.2.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CNFNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC X(4) VALUE "ABCD".
       01  N  PIC 9(2) VALUE 42.
       01  X  PIC X(2) VALUE "XY".
       01  R  PIC Z9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14CNFNB" AS NESTED
               USING BY REFERENCE A BY CONTENT N BY CONTENT X
               RETURNING R
           DISPLAY "A [" A "] X [" X "] R [" R "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CNFNB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC Z(5)9.99.
       LINKAGE SECTION.
       01  FA PIC X(4).
       01  FN PIC 9(6)V9(2).
       01  FX PIC X(5).
       01  FR PIC Z9.9.
       PROCEDURE DIVISION USING BY REFERENCE FA FN FX
           RETURNING FR.
       MAIN-P.
           MOVE FN TO E
           DISPLAY "FA [" FA "] FN [" E "] FX [" FX "]"
           MOVE "WXYZ" TO FA
           MOVE "12345" TO FX
           COMPUTE FR = FN / 4
           EXIT PROGRAM.
       END PROGRAM S14CNFNB.
       END PROGRAM S14CNFNA.
