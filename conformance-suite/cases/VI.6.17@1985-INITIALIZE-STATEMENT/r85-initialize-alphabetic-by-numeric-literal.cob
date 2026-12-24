      *>--- conformance-case
      *> id: r85-initialize-alphabetic-by-numeric-literal
      *> rules: [1985-SR-VI.6.17.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.17.3 SR2: "Each category stated in the REPLACING
      *> phrase must be a permissible category as a receiving operand
      *> in a MOVE statement where the corresponding data item
      *> referenced by identifier-2 or literal-1 is used as the sending
      *> operand."
      *> A numeric literal may not be moved to an alphabetic data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C39.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC A(4).
       PROCEDURE DIVISION.
       M.
           INITIALIZE G REPLACING ALPHABETIC DATA BY 5.
           STOP RUN.
