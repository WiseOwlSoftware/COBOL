*>--- conformance-case
*> id: property-two-levels-below-a-constant-record
*> rules: [SR-13.18.42.3-5, 2014-SR-13.18.42.2-5]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: property-two-levels-below-a-constant-record-control
*> source-format: free
*>---
*> §2023:13.18.42.3 SR5 and §2014:13.18.42.2 SR5: "If the PROPERTY clause is specified in a data item described with the
*> CONSTANT RECORD clause, or in any data item subordinate to a data item described with the CONSTANT RECORD clause, the
*> SET phrase shall be specified." K is subordinate to the group G, which is subordinate to the constant record C, and its
*> PROPERTY clause has no SET phrase.
*> A compiler that asks only K and the entry directly above it for the CONSTANT RECORD clause accepts the line.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2PRMX.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM P7D2PRMX.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2PRKX.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C CONSTANT RECORD.
   05 G.
      10 K PIC 9 VALUE 1 PROPERTY. *> <<
PROCEDURE DIVISION.
END OBJECT.
END CLASS P7D2PRKX.
