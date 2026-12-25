*>--- conformance-case
*> id: any-length-bad-picture
*> rules: [SR-13.18.2.3-1, 2014-SR-13.18.2.2-1,
*>    2002-SR-13.16.2.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: any-length-bad-picture-ok
*> source-format: free
*>---
      *> §2023:13.18.2.3 SR1: "A PICTURE clause shall be specified for the
      *> subject of the entry. The character-string specified in that
      *> PICTURE clause shall be one instance of the picture symbol 'N',
      *> 'X', or '1'." (§2002:13.16.2.2 SR4 and §2014:13.18.2.2 SR1 say the
      *> same.)
      *> This leg: the character-string is two instances of X.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALNBPP9AL.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALNBPCP9AL.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(2) ANY LENGTH. *> <<
PROCEDURE DIVISION USING L.
M.
    EXIT PROGRAM.
END PROGRAM ALNBPCP9AL.
END PROGRAM ALNBPP9AL.
