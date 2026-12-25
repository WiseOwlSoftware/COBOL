      *>--- conformance-case
      *> id: subtract-composite-with-a-literal-85
      *> rules: [1985-SR-VI.6.26.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: subtract-composite-with-a-literal-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR3: "The composite of operands must not
      *> contain more than 18 digits", and "In format 1 the composite of
      *> operands is determined by using all of the operands in a given
      *> statement." The nine decimal places of the literal and the ten
      *> integer places of A make 19 digits. Fails if the composite is
      *> determined from the data items alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(10) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SUBTRACT .000000001 FROM A.
           DISPLAY "DONE".
           STOP RUN.
