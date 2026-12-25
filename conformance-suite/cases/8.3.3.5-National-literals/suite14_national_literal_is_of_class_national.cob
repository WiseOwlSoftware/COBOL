      *>--- conformance-case
      *> id: suite14_national_literal_is_of_class_national
      *> rules: [GR-8.3.3.5.4-2, 2002-GR-8.3.1.2.4.3-2,
      *>    2014-GR-8.3.1.2.4.3-2, GR-8.3.3.1-p1, 2002-GR-8.3.1.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.2.4.3 GR2: "National literals are of the class
      *> and category national."
      *> The literal stands where class national is required or
      *> changes the result. Argument-1 of DISPLAY-OF shall be of
      *> class national, and a basic letter has one counterpart in the
      *> alphanumeric character set. BYTE-LENGTH of the literal is
      *> that of a national item of the same length. A receiver of
      *> category national-edited is filled from it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NLCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N3 PIC N(3) VALUE SPACE.
       01 X3 PIC X(3).
       01 NE PIC NN/N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION DISPLAY-OF (N"ABC") TO X3
           IF X3 = "ABC" DISPLAY "ARGUMENT OF DISPLAY-OF"
           ELSE DISPLAY "DISPLAY-OF DIFFERS" END-IF
           IF FUNCTION BYTE-LENGTH (N"ABC") = FUNCTION BYTE-LENGTH (N3)
               DISPLAY "BYTES OF A NATIONAL ITEM"
           ELSE DISPLAY "BYTES DIFFER" END-IF
           MOVE N"ABC" TO NE
           IF NE = N"AB/C" DISPLAY "NATIONAL EDITING"
           ELSE DISPLAY "EDITING DIFFERS" END-IF
           STOP RUN.
