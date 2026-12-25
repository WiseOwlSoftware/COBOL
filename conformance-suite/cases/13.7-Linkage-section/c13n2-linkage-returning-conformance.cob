      *>--- conformance-case
      *> id: c13n2-linkage-returning-conformance
      *> rules: [SR-13.7.3-3, 2014-SR-13.7.2-3, 2002-SR-13.6.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-linkage-returning-conformance-ok
      *> source-format: fixed
      *>---
      *> §2023:13.7.3 SR3: "The description of the parameters and the
      *> returning item that appear in a linkage section shall follow the
      *> rules specified in 14.8.2, Parameters and 14.8.3, Returning items"
      *> (§2002:13.6.2 SR3 names 14.7 and §2014:13.7.2 SR3 names 14.8,
      *> Conformance for parameters and returning items).
      *> This leg (returning item): the returning item of the program is
      *> two characters and the item that receives it in the CALL statement
      *> is three.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2LM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RG PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "C13N2LS" AS NESTED RETURNING RG
           DISPLAY RG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2LS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 SG PIC X(2).
       PROCEDURE DIVISION RETURNING SG.
       S1.
           MOVE "AB" TO SG
           GOBACK.
       END PROGRAM C13N2LS.
       END PROGRAM C13N2LM.
