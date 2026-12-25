*>--- conformance-case
*> id: any-length-outermost
*> rules: [SR-13.18.2.3-2, 2014-SR-13.18.2.2-2,
*>    2002-SR-13.16.2.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: any-length-outermost-ok
*> source-format: free
*>---
      *> §2023:13.18.2.3 SR2: "The ANY LENGTH clause may be specified only
      *> in an elementary level 1 entry in the linkage section of a
      *> function, of a contained program, or of a method that is not a
      *> property method." (§2002:13.16.2.2 SR1 and §2014:13.18.2.2 SR2 say
      *> the same.)
      *> This leg: the program is an outermost program.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALNOUTP9AL.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X ANY LENGTH. *> <<
PROCEDURE DIVISION USING L.
MAIN.
    DISPLAY "DONE".
           STOP RUN.
END PROGRAM ALNOUTP9AL.
