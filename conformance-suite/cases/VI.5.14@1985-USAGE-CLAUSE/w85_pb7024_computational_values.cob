      *>--- conformance-case
      *> id: w85_pb7024_computational_values
      *> rules: [1985-SR-VI.5.14.3-4]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024. §1985:VI.5.14.3 SR4: "COMP is an abbreviation
      *> for COMPUTATIONAL." CU says USAGE IS COMPUTATIONAL, CC says
      *> USAGE IS COMP and CR says COMPUTATIONAL with IS omitted; each
      *> is accepted and each starts at zero by VALUE ZERO, so CU, CC
      *> and CR compare equal: "COMP=COMPUTATIONAL". Nothing else of a
      *> COMPUTATIONAL item is shown: "Each implementor specifies the
      *> precise effect of the USAGE IS COMPUTATIONAL clause upon the
      *> alignment and representation of the data item in the storage
      *> of the computer, including the representation of any
      *> algebraic sign, and upon the range of values that the data
      *> item can hold" (§1985:VI.5.14.4 GR4), so the program stores
      *> no value but the zero of its VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CU   PIC S9(4) USAGE IS COMPUTATIONAL VALUE ZERO.
       01  CC   PIC S9(4) USAGE IS COMP VALUE ZERO.
       01  CR   PIC S9(4) COMPUTATIONAL VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF CU = CC AND CC = CR AND CU = ZERO
               DISPLAY "COMP=COMPUTATIONAL"
           ELSE
               DISPLAY "COMP DIFFERS"
           END-IF.
           STOP RUN.
