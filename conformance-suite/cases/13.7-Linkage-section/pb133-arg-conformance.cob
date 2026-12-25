*>--- conformance-case
*> id: pb133-arg-conformance
*> rules: [SR-13.7.3-3, GR-14.8.2.3.2-L2.2, SR-14.9.4.3-25,
*>    GR-14.8.1-p1, 2014-SR-13.7.2-3, 2002-SR-13.6.2-3,
*>    2014-SR-14.9.4.2-25, 2002-SR-14.8.4.2-22]
*> flag: {kind: syntax, at: {from: 2002}, why: "the descriptions of the argument and of the formal parameter are both in the source text of the compilation group"}
*> control: pb133-arg-conformance-ok
*> source-format: free
*>---
      *> §2023:13.7.3 SR3: "The description of the parameters and the
      *> returning item that appear in a linkage section shall follow the
      *> rules specified in 14.8.2, Parameters and 14.8.3, Returning items"
      *> (§2002:13.6.2 SR3 names 14.7 and §2014:13.7.2 SR3 names 14.8,
      *> Conformance for parameters and returning items).
      *> This leg (parameters): a six-digit argument is passed by reference
      *> to a formal parameter of four digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(6) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING W-A OMITTED *> <<
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-C PIC 9(4).
       PROCEDURE DIVISION USING L-A OPTIONAL L-B OPTIONAL L-C.
       P.
           IF L-B IS OMITTED DISPLAY "B-OMITTED" END-IF
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           IF L-A IS NOT OMITTED DISPLAY "A-PRESENT" END-IF
           GOBACK.
       END PROGRAM S1.
       END PROGRAM OM1.
